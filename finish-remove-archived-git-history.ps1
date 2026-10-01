[CmdletBinding()]
param(
    [switch]$Execute
)

$archiveRoot = (
    Resolve-Path -LiteralPath 'C:\Users\Owner\Desktop\_Organized Desktop'
).Path.TrimEnd('\')

$configuredTargets = @(
    '02 Build Projects\buildaffiliate\.git'
    '02 Build Projects\buildagenthelpdesk\.git'
    '02 Build Projects\buildagentteachGEM\.git'
    '02 Build Projects\buildagentteaching\.git'
    '02 Build Projects\buildanalytics\.git'
    '04 JavaScript Training\jsdrillapp\.git'
    '04 JavaScript Training\jstrain1\.git'
    '04 JavaScript Training\jstrain2.2\.git'
    '05 Numbered Experiments\ww5\.git'
    '06 AI And Learning\aiapplybotjs\.git'
    '06 AI And Learning\claudeailab\.git'
    '06 AI And Learning\codehelper\.git'
    '06 AI And Learning\think\.git'
    '12 Other Projects\3buildhyper\.git'
    '12 Other Projects\andie\.git'
    '12 Other Projects\appmaketrck\.git'
    '12 Other Projects\GlobGame\.git'
)

$targets = [System.Collections.Generic.List[string]]::new()

foreach ($relative in $configuredTargets) {
    $candidate = Join-Path $archiveRoot $relative
    if (-not (Test-Path -LiteralPath $candidate -PathType Container)) {
        continue
    }

    $resolved = (Resolve-Path -LiteralPath $candidate).Path.TrimEnd('\')
    if (-not $resolved.StartsWith(
        $archiveRoot + '\',
        [System.StringComparison]::OrdinalIgnoreCase
    )) {
        throw "Git history escaped the approved archive: $resolved"
    }

    if ((Split-Path -Leaf $resolved) -ine '.git') {
        throw "Target name did not match .git: $resolved"
    }

    $item = Get-Item -LiteralPath $resolved -Force
    if ($item.Attributes -band [System.IO.FileAttributes]::ReparsePoint) {
        throw "Refusing a reparse-point Git directory: $resolved"
    }

    $targets.Add($resolved)
}

Write-Host "Validated remaining Git histories: $($targets.Count)"
$targets

if (-not $Execute) {
    Write-Host 'Dry run only. Pass -Execute to permanently remove them.'
    exit 0
}

$before = Get-CimInstance Win32_LogicalDisk -Filter "DeviceID='C:'"
$removed = 0
$failed = [System.Collections.Generic.List[object]]::new()

foreach ($target in $targets) {
    try {
        foreach ($file in [System.IO.Directory]::EnumerateFiles(
            $target,
            '*',
            [System.IO.SearchOption]::AllDirectories
        )) {
            [System.IO.File]::SetAttributes(
                $file,
                [System.IO.FileAttributes]::Normal
            )
        }

        $directories = @(
            [System.IO.Directory]::EnumerateDirectories(
                $target,
                '*',
                [System.IO.SearchOption]::AllDirectories
            )
        ) | Sort-Object Length -Descending

        foreach ($directory in $directories) {
            [System.IO.File]::SetAttributes(
                $directory,
                [System.IO.FileAttributes]::Directory
            )
        }

        [System.IO.File]::SetAttributes(
            $target,
            [System.IO.FileAttributes]::Directory
        )
        [System.IO.Directory]::Delete('\\?\' + $target, $true)
        $removed++
    }
    catch {
        $failed.Add([pscustomobject]@{
            Path = $target
            Error = $_.Exception.Message
        })
    }
}

$after = Get-CimInstance Win32_LogicalDisk -Filter "DeviceID='C:'"

Write-Host "Git histories removed: $removed"
Write-Host "Failed removals: $($failed.Count)"

if ($failed.Count -gt 0) {
    $failed | Format-Table -Wrap
}

Write-Host ('Recovered: {0:N3} GB' -f (
    ($after.FreeSpace - $before.FreeSpace) / 1GB
))
