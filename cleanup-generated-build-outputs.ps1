[CmdletBinding()]
param(
    [switch]$Execute,
    [ValidateRange(1, 20)]
    [int]$MaxDepth = 8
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

$candidateNames = [System.Collections.Generic.HashSet[string]]::new(
    [System.StringComparer]::OrdinalIgnoreCase
)
@('dist', 'build', 'out', 'bin', 'obj') |
    ForEach-Object { [void]$candidateNames.Add($_) }

$queue = [System.Collections.Generic.Queue[object]]::new()
foreach ($root in $roots) {
    $queue.Enqueue([pscustomobject]@{
        Path = $root
        Depth = 0
        Root = $root
    })
}

$candidates = [System.Collections.Generic.List[object]]::new()

while ($queue.Count -gt 0) {
    $item = $queue.Dequeue()
    if ($item.Depth -ge $MaxDepth) {
        continue
    }

    try {
        $children = [System.IO.Directory]::EnumerateDirectories($item.Path)
    }
    catch {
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

            if ($candidateNames.Contains($info.Name)) {
                if (-not $resolved.StartsWith(
                    $item.Root + '\',
                    [System.StringComparison]::OrdinalIgnoreCase
                )) {
                    throw "Candidate escaped approved root: $resolved"
                }

                $candidates.Add([pscustomobject]@{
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

function Find-NearestRepository {
    param(
        [string]$StartPath,
        [string]$Boundary
    )

    $current = [System.IO.DirectoryInfo]::new($StartPath)
    while ($null -ne $current) {
        if (-not (
            $current.FullName -ieq $Boundary -or
            $current.FullName.StartsWith(
                $Boundary + '\',
                [System.StringComparison]::OrdinalIgnoreCase
            )
        )) {
            break
        }

        if (Test-Path -LiteralPath (Join-Path $current.FullName '.git')) {
            return $current.FullName
        }

        $current = $current.Parent
    }

    return $null
}

function Has-ProjectMarker {
    param(
        [string]$StartPath,
        [string]$CandidateName
    )

    $current = [System.IO.DirectoryInfo]::new($StartPath)
    for ($level = 0; $level -lt 3 -and $null -ne $current; $level++) {
        $dotNetMarkers = @(
            Get-ChildItem -LiteralPath $current.FullName -File -ErrorAction SilentlyContinue |
                Where-Object { $_.Extension -in @('.csproj', '.fsproj', '.vbproj', '.sln') }
        )

        if ($CandidateName -in @('bin', 'obj')) {
            if ($dotNetMarkers.Count -gt 0) {
                return $true
            }
        }
        else {
            $fixedMarkers = @(
                'package.json'
                'pyproject.toml'
                'setup.py'
                'CMakeLists.txt'
                'Cargo.toml'
                'pom.xml'
                'build.gradle'
                'build.gradle.kts'
                'gradlew'
            )

            if ($dotNetMarkers.Count -gt 0) {
                return $true
            }

            foreach ($marker in $fixedMarkers) {
                if (Test-Path -LiteralPath (Join-Path $current.FullName $marker)) {
                    return $true
                }
            }
        }

        $current = $current.Parent
    }

    return $false
}

$eligible = [System.Collections.Generic.List[object]]::new()
$skippedTracked = [System.Collections.Generic.List[object]]::new()
$skippedUnproven = [System.Collections.Generic.List[object]]::new()

foreach ($candidate in @($candidates | Sort-Object Path -Unique)) {
    $repo = Find-NearestRepository -StartPath (
        Split-Path -Parent $candidate.Path
    ) -Boundary $candidate.Root

    if ($repo) {
        $relative = $candidate.Path.Substring($repo.Length).TrimStart('\')
        $relativeGit = $relative.Replace('\', '/')
        $tracked = @(& git -C $repo ls-files -- $relativeGit 2>$null)

        if ($tracked.Count -gt 0) {
            $skippedTracked.Add($candidate)
            continue
        }

        & git -C $repo check-ignore -q -- ($relativeGit + '/') 2>$null
        if ($LASTEXITCODE -eq 0) {
            $eligible.Add([pscustomobject]@{
                Name = $candidate.Name
                Path = $candidate.Path
                Root = $candidate.Root
                Evidence = 'ignored by Git; no tracked files'
            })
            continue
        }

        $skippedUnproven.Add($candidate)
        continue
    }

    if (Has-ProjectMarker -StartPath (
        Split-Path -Parent $candidate.Path
    ) -CandidateName $candidate.Name) {
        $eligible.Add([pscustomobject]@{
            Name = $candidate.Name
            Path = $candidate.Path
            Root = $candidate.Root
            Evidence = 'project marker; no repository found'
        })
    }
    else {
        $skippedUnproven.Add($candidate)
    }
}

Write-Host "Discovered candidates: $($candidates.Count)"
Write-Host "Eligible generated outputs: $($eligible.Count)"
Write-Host "Skipped with tracked files: $($skippedTracked.Count)"
Write-Host "Skipped without enough evidence: $($skippedUnproven.Count)"

$eligible |
    Group-Object Name |
    Sort-Object Count -Descending |
    Select-Object Count, Name |
    Format-Table -AutoSize

if (-not $Execute) {
    Write-Host 'Dry run only. Pass -Execute to remove eligible outputs.'
    exit 0
}

$before = Get-CimInstance Win32_LogicalDisk -Filter "DeviceID='C:'"
$deleted = [System.Collections.Generic.List[object]]::new()
$failed = [System.Collections.Generic.List[object]]::new()

foreach ($target in $eligible) {
    try {
        if (-not (Test-Path -LiteralPath $target.Path -PathType Container)) {
            continue
        }

        $current = Get-Item -LiteralPath $target.Path -Force
        $currentPath = $current.FullName.TrimEnd('\')

        if ($current.Attributes -band [System.IO.FileAttributes]::ReparsePoint) {
            throw 'Refusing to remove a reparse point.'
        }

        if (-not $candidateNames.Contains($current.Name)) {
            throw 'Directory name no longer matches the output allowlist.'
        }

        if (-not $currentPath.StartsWith(
            $target.Root + '\',
            [System.StringComparison]::OrdinalIgnoreCase
        )) {
            throw 'Resolved path escaped the approved root.'
        }

        [System.IO.Directory]::Delete('\\?\' + $currentPath, $true)
        $deleted.Add($target)
    }
    catch {
        $failed.Add([pscustomobject]@{
            Path = $target.Path
            Error = $_.Exception.Message
        })
    }
}

Write-Host "Deleted generated outputs: $($deleted.Count)"
Write-Host "Failed generated outputs: $($failed.Count)"

$deleted |
    Group-Object Name |
    Sort-Object Count -Descending |
    Select-Object Count, Name |
    Format-Table -AutoSize

if ($failed.Count -gt 0) {
    $failed | Format-Table -Wrap
}

$after = Get-CimInstance Win32_LogicalDisk -Filter "DeviceID='C:'"
Write-Host ('Recovered: {0:N3} GB' -f (
    ($after.FreeSpace - $before.FreeSpace) / 1GB
))
