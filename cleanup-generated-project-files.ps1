[CmdletBinding()]
param(
    [switch]$Execute,
    [ValidateRange(1, 20)]
    [int]$MaxDepth = 5,
    [string[]]$TargetName,
    [ValidateRange(0, 10000)]
    [int]$MaxTargets = 0,
    [switch]$UseDotNetDelete,
    [switch]$UseExtendedPath
)

$ErrorActionPreference = 'Stop'

$configuredRoots = @(
    'C:\Users\Owner\Desktop'
    'C:\Users\Owner\Documents'
    'C:\Users\Owner\Downloads'
    'C:\Users\Owner\inventory-system'
    'C:\Users\Owner\jeopardy-game-refactor'
    'C:\Users\Owner\jep vs code'
    'C:\Users\Owner\JSDrill'
    'C:\Users\Owner\rewritepy2js'
    'C:\Users\Owner\stellar-conquest'
    'C:\Users\Owner\stellar-conquest-architecture'
    'C:\Users\Owner\obsidian-claude'
)

$roots = @(
    $configuredRoots |
        Where-Object { Test-Path -LiteralPath $_ -PathType Container } |
        ForEach-Object { (Resolve-Path -LiteralPath $_).Path.TrimEnd('\') }
)

$safeNames = [System.Collections.Generic.HashSet[string]]::new(
    [System.StringComparer]::OrdinalIgnoreCase
)

@(
    'node_modules'
    '.venv'
    'venv'
    '__pycache__'
    '.pytest_cache'
    '.mypy_cache'
    '.ruff_cache'
    '.tox'
    '.nox'
    '.next'
    '.nuxt'
    '.parcel-cache'
    '.turbo'
    'coverage'
    'target'
    '.gradle'
    '.angular'
    'bower_components'
    '.expo'
    'DerivedData'
) | ForEach-Object { [void]$safeNames.Add($_) }

$queue = [System.Collections.Generic.Queue[object]]::new()
foreach ($root in $roots) {
    $queue.Enqueue([pscustomobject]@{
        Path = $root
        Depth = 0
        Root = $root
    })
}

$discovered = [System.Collections.Generic.List[object]]::new()

while ($queue.Count -gt 0) {
    $item = $queue.Dequeue()
    if ($item.Depth -ge $MaxDepth) {
        continue
    }

    try {
        $children = [System.IO.Directory]::EnumerateDirectories($item.Path)
    }
    catch {
        Write-Warning "Could not inspect $($item.Path): $($_.Exception.Message)"
        continue
    }

    foreach ($child in $children) {
        try {
            $info = [System.IO.DirectoryInfo]::new($child)

            if ($info.Attributes -band [System.IO.FileAttributes]::ReparsePoint) {
                continue
            }

            if ($info.Name -ieq '.git') {
                continue
            }

            $resolved = $info.FullName.TrimEnd('\')

            if ($safeNames.Contains($info.Name)) {
                if (-not $resolved.StartsWith(
                    $item.Root + '\',
                    [System.StringComparison]::OrdinalIgnoreCase
                )) {
                    throw "Target escaped approved root: $resolved"
                }

                $discovered.Add([pscustomobject]@{
                    Name = $info.Name
                    Path = $resolved
                    Root = $item.Root
                })
                continue
            }

            $queue.Enqueue([pscustomobject]@{
                Path = $resolved
                Depth = $item.Depth + 1
                Root = $item.Root
            })
        }
        catch {
            Write-Warning "Could not inspect ${child}: $($_.Exception.Message)"
        }
    }
}

$targets = @($discovered | Sort-Object Path -Unique)

if ($TargetName.Count -gt 0) {
    $requestedNames = [System.Collections.Generic.HashSet[string]]::new(
        [System.StringComparer]::OrdinalIgnoreCase
    )

    foreach ($name in $TargetName) {
        if (-not $safeNames.Contains($name)) {
            throw "Requested target name is not allowlisted: $name"
        }
        [void]$requestedNames.Add($name)
    }

    $targets = @($targets | Where-Object { $requestedNames.Contains($_.Name) })
}

if ($MaxTargets -gt 0) {
    $targets = @($targets | Select-Object -First $MaxTargets)
}

Write-Host "Validated targets: $($targets.Count)"
$targets |
    Group-Object Name |
    Sort-Object Count -Descending |
    Select-Object Count, Name |
    Format-Table -AutoSize

if (-not $Execute) {
    Write-Host 'Dry run only. Pass -Execute to remove these directories.'
    exit 0
}

$before = Get-CimInstance Win32_LogicalDisk -Filter "DeviceID='C:'"
$deleted = [System.Collections.Generic.List[object]]::new()
$failed = [System.Collections.Generic.List[object]]::new()
$index = 0

foreach ($target in $targets) {
    $index++

    try {
        if (-not (Test-Path -LiteralPath $target.Path -PathType Container)) {
            continue
        }

        $current = Get-Item -LiteralPath $target.Path -Force
        $currentPath = $current.FullName.TrimEnd('\')

        if ($current.Attributes -band [System.IO.FileAttributes]::ReparsePoint) {
            throw 'Refusing to remove a reparse point.'
        }

        if (-not $safeNames.Contains($current.Name)) {
            throw 'Directory name no longer matches the allowlist.'
        }

        if (-not $currentPath.StartsWith(
            $target.Root + '\',
            [System.StringComparison]::OrdinalIgnoreCase
        )) {
            throw 'Resolved path escaped the approved root.'
        }

        if ($UseDotNetDelete) {
            $deletePath = if ($UseExtendedPath) {
                '\\?\' + $currentPath
            }
            else {
                $currentPath
            }

            try {
                [System.IO.Directory]::Delete($deletePath, $true)
            }
            catch {
                if (Test-Path -LiteralPath $currentPath -PathType Container) {
                    Remove-Item -LiteralPath $currentPath -Recurse -Force
                }
            }
        }
        else {
            Remove-Item -LiteralPath $currentPath -Recurse -Force
        }
        $deleted.Add([pscustomobject]@{
            Name = $target.Name
            Path = $currentPath
        })
    }
    catch {
        $failed.Add([pscustomobject]@{
            Path = $target.Path
            Error = $_.Exception.Message
        })
    }

    if (($index % 20) -eq 0) {
        Write-Host (
            'Processed {0}/{1}; deleted {2}; failed {3}' -f
            $index,
            $targets.Count,
            $deleted.Count,
            $failed.Count
        )
    }
}

Write-Host 'Deleted by type:'
$deleted |
    Group-Object Name |
    Sort-Object Count -Descending |
    Select-Object Count, Name |
    Format-Table -AutoSize

Write-Host "Deleted total: $($deleted.Count)"
Write-Host "Failed total: $($failed.Count)"

if ($failed.Count -gt 0) {
    $failed | Format-Table -Wrap
}

$after = Get-CimInstance Win32_LogicalDisk -Filter "DeviceID='C:'"
$recovered = ($after.FreeSpace - $before.FreeSpace) / 1GB

Write-Host ('Free before: {0:N3} GB' -f ($before.FreeSpace / 1GB))
Write-Host ('Free after:  {0:N3} GB' -f ($after.FreeSpace / 1GB))
Write-Host ('Recovered:   {0:N3} GB' -f $recovered)
