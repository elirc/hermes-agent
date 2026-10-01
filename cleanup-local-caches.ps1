[CmdletBinding()]
param(
    [switch]$Execute,
    [ValidateRange(0, 720)]
    [int]$MinimumTempAgeHours = 12
)

$ErrorActionPreference = 'Stop'
$tempRoot = (
    Resolve-Path -LiteralPath 'C:\Users\Owner\AppData\Local\Temp'
).Path.TrimEnd('\')
$npxRoot = 'C:\Users\Owner\AppData\Local\npm-cache\_npx'
$cutoff = (Get-Date).AddHours(-$MinimumTempAgeHours)

$targets = [System.Collections.Generic.List[object]]::new()

if (Test-Path -LiteralPath $npxRoot -PathType Container) {
    $resolvedNpx = (Resolve-Path -LiteralPath $npxRoot).Path.TrimEnd('\')
    if (-not $resolvedNpx.StartsWith(
        'C:\Users\Owner\AppData\Local\npm-cache\',
        [System.StringComparison]::OrdinalIgnoreCase
    )) {
        throw "npx cache escaped its approved root: $resolvedNpx"
    }

    $targets.Add([pscustomobject]@{
        Category = 'npx cache'
        Path = $resolvedNpx
        Root = 'C:\Users\Owner\AppData\Local\npm-cache'
    })
}

Get-ChildItem -LiteralPath $tempRoot -Force -ErrorAction SilentlyContinue |
    Where-Object {
        $_.LastWriteTime -lt $cutoff -and
        -not ($_.Attributes -band [System.IO.FileAttributes]::ReparsePoint)
    } |
    ForEach-Object {
        $resolved = $_.FullName
        if (-not $resolved.StartsWith(
            $tempRoot + '\',
            [System.StringComparison]::OrdinalIgnoreCase
        )) {
            throw "Temp target escaped its approved root: $resolved"
        }

        $targets.Add([pscustomobject]@{
            Category = 'old temp item'
            Path = $resolved
            Root = $tempRoot
        })
    }

Write-Host "Validated cache/temp targets: $($targets.Count)"
$targets |
    Group-Object Category |
    Sort-Object Count -Descending |
    Select-Object Count, Name |
    Format-Table -AutoSize

if (-not $Execute) {
    Write-Host 'Dry run only. Pass -Execute to remove validated targets.'
    exit 0
}

$before = Get-CimInstance Win32_LogicalDisk -Filter "DeviceID='C:'"
$deleted = [System.Collections.Generic.List[object]]::new()
$failed = [System.Collections.Generic.List[object]]::new()

foreach ($target in $targets) {
    try {
        if (-not (Test-Path -LiteralPath $target.Path)) {
            continue
        }

        $item = Get-Item -LiteralPath $target.Path -Force
        if ($item.Attributes -band [System.IO.FileAttributes]::ReparsePoint) {
            throw 'Refusing to remove a reparse point.'
        }

        if (-not $item.FullName.StartsWith(
            $target.Root.TrimEnd('\') + '\',
            [System.StringComparison]::OrdinalIgnoreCase
        )) {
            throw 'Resolved target escaped the approved root.'
        }

        if ($item.PSIsContainer) {
            [System.IO.Directory]::Delete('\\?\' + $item.FullName, $true)
        }
        else {
            [System.IO.File]::Delete('\\?\' + $item.FullName)
        }

        $deleted.Add($target)
    }
    catch {
        $failed.Add([pscustomobject]@{
            Path = $target.Path
            Error = $_.Exception.Message
        })
    }
}

Write-Host "Deleted cache/temp targets: $($deleted.Count)"
Write-Host "Skipped or failed targets: $($failed.Count)"

if ($failed.Count -gt 0) {
    $failed | Select-Object -First 30 | Format-Table -Wrap
}

$after = Get-CimInstance Win32_LogicalDisk -Filter "DeviceID='C:'"
Write-Host ('Recovered: {0:N3} GB' -f (
    ($after.FreeSpace - $before.FreeSpace) / 1GB
))
