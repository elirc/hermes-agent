[CmdletBinding()]
param(
    [switch]$Execute
)

$ErrorActionPreference = 'Stop'

$expectedSnapshotParent = (
    Resolve-Path -LiteralPath 'C:\Users\Owner\Desktop\geminiorganized'
).Path.TrimEnd('\')
$snapshotPath = (
    Join-Path $expectedSnapshotParent '_Organized Desktop'
).TrimEnd('\')
$snapshotExists = Test-Path -LiteralPath $snapshotPath -PathType Container

if ($snapshotExists -and (
    (Split-Path -Parent $snapshotPath) -ine $expectedSnapshotParent
)) {
    throw "Snapshot parent did not match the approved location: $snapshotPath"
}

if ($snapshotExists -and (
    (Split-Path -Leaf $snapshotPath) -ine '_Organized Desktop'
)) {
    throw "Snapshot name did not match the approved target: $snapshotPath"
}

$archiveRoots = @(
    'C:\Users\Owner\Desktop\_Organized Desktop'
    'C:\Users\Owner\Desktop\geminiorganized'
) |
    ForEach-Object {
        (Resolve-Path -LiteralPath $_).Path.TrimEnd('\')
    }

$queue = [System.Collections.Generic.Queue[object]]::new()
foreach ($root in $archiveRoots) {
    $queue.Enqueue([pscustomobject]@{
        Path = $root
        Root = $root
    })
}

$gitTargets = [System.Collections.Generic.List[object]]::new()

while ($queue.Count -gt 0) {
    $item = $queue.Dequeue()

    if ($item.Path -ieq $snapshotPath) {
        continue
    }

    $gitPath = Join-Path $item.Path '.git'
    if (Test-Path -LiteralPath $gitPath) {
        $gitItem = Get-Item -LiteralPath $gitPath -Force

        if ($gitItem.Attributes -band [System.IO.FileAttributes]::ReparsePoint) {
            Write-Warning "Skipping reparse-point Git metadata: $gitPath"
        }
        else {
            $resolvedGit = $gitItem.FullName.TrimEnd('\')
            if (-not $resolvedGit.StartsWith(
                $item.Root + '\',
                [System.StringComparison]::OrdinalIgnoreCase
            )) {
                throw "Git metadata escaped its approved root: $resolvedGit"
            }

            if ((Split-Path -Leaf $resolvedGit) -ine '.git') {
                throw "Git metadata name changed unexpectedly: $resolvedGit"
            }

            $gitTargets.Add([pscustomobject]@{
                Path = $resolvedGit
                Root = $item.Root
                IsDirectory = $gitItem.PSIsContainer
            })
        }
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

            if ($resolved -ieq $snapshotPath) {
                continue
            }

            if (-not $resolved.StartsWith(
                $item.Root + '\',
                [System.StringComparison]::OrdinalIgnoreCase
            )) {
                throw "Traversal escaped its approved root: $resolved"
            }

            $queue.Enqueue([pscustomobject]@{
                Path = $resolved
                Root = $item.Root
            })
        }
        catch {
            Write-Warning "Could not inspect ${child}: $($_.Exception.Message)"
        }
    }
}

$gitTargets = @($gitTargets | Sort-Object Path -Unique)

Write-Host "Snapshot target exists: $snapshotExists"
if ($snapshotExists) {
    Write-Host "Snapshot target: $snapshotPath"
}
Write-Host "Nested Git metadata targets: $($gitTargets.Count)"
$gitTargets |
    Group-Object Root |
    Sort-Object Count -Descending |
    Select-Object Count, Name |
    Format-Table -AutoSize

if (-not $Execute) {
    Write-Host (
        'Dry run only. Pass -Execute to permanently remove the snapshot ' +
        'and nested Git histories.'
    )
    exit 0
}

$before = Get-CimInstance Win32_LogicalDisk -Filter "DeviceID='C:'"
$failed = [System.Collections.Generic.List[object]]::new()
$removedGit = 0
$snapshotRemoved = $false

if ($snapshotExists) {
try {
    $currentSnapshot = Get-Item -LiteralPath $snapshotPath -Force
    $currentSnapshotPath = $currentSnapshot.FullName.TrimEnd('\')

    if ($currentSnapshot.Attributes -band [System.IO.FileAttributes]::ReparsePoint) {
        throw 'Refusing to remove a snapshot reparse point.'
    }

    if ((Split-Path -Parent $currentSnapshotPath) -ine $expectedSnapshotParent) {
        throw 'Snapshot parent changed before deletion.'
    }

    if ((Split-Path -Leaf $currentSnapshotPath) -ine '_Organized Desktop') {
        throw 'Snapshot name changed before deletion.'
    }

    [System.IO.Directory]::Delete('\\?\' + $currentSnapshotPath, $true)
    $snapshotRemoved = $true
}
catch {
    $failed.Add([pscustomobject]@{
        Path = $snapshotPath
        Error = $_.Exception.Message
    })
}
}

foreach ($target in $gitTargets) {
    try {
        if (-not (Test-Path -LiteralPath $target.Path)) {
            continue
        }

        $current = Get-Item -LiteralPath $target.Path -Force
        $currentPath = $current.FullName.TrimEnd('\')

        if ($current.Attributes -band [System.IO.FileAttributes]::ReparsePoint) {
            throw 'Refusing to remove a reparse point.'
        }

        if ((Split-Path -Leaf $currentPath) -ine '.git') {
            throw 'Git metadata name changed before deletion.'
        }

        if (-not $currentPath.StartsWith(
            $target.Root + '\',
            [System.StringComparison]::OrdinalIgnoreCase
        )) {
            throw 'Git metadata escaped its approved root.'
        }

        if ($current.PSIsContainer) {
            try {
                [System.IO.Directory]::Delete('\\?\' + $currentPath, $true)
            }
            catch {
                if (Test-Path -LiteralPath $currentPath -PathType Container) {
                    foreach ($file in [System.IO.Directory]::EnumerateFiles(
                        $currentPath,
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
                            $currentPath,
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
                        $currentPath,
                        [System.IO.FileAttributes]::Directory
                    )
                    [System.IO.Directory]::Delete(
                        '\\?\' + $currentPath,
                        $true
                    )
                }
            }
        }
        else {
            [System.IO.File]::Delete('\\?\' + $currentPath)
        }

        $removedGit++
    }
    catch {
        $failed.Add([pscustomobject]@{
            Path = $target.Path
            Error = $_.Exception.Message
        })
    }
}

$after = Get-CimInstance Win32_LogicalDisk -Filter "DeviceID='C:'"

Write-Host "Snapshot removed: $snapshotRemoved"
Write-Host "Git histories removed: $removedGit"
Write-Host "Failed removals: $($failed.Count)"

if ($failed.Count -gt 0) {
    $failed | Format-Table -Wrap
}

Write-Host ('Free before: {0:N3} GB' -f ($before.FreeSpace / 1GB))
Write-Host ('Free after:  {0:N3} GB' -f ($after.FreeSpace / 1GB))
Write-Host ('Recovered:   {0:N3} GB' -f (
    ($after.FreeSpace - $before.FreeSpace) / 1GB
))
