[CmdletBinding()]
param(
    [switch]$Execute
)

$downloadsRoot = 'C:\Users\Owner\Downloads'
$original = Join-Path $downloadsRoot 'screening-part3.tar'
$duplicates = @(
    (Join-Path $downloadsRoot 'screening-part3 (1).tar')
    (Join-Path $downloadsRoot 'screening-part3 (2).tar')
)

$root = (Resolve-Path -LiteralPath $downloadsRoot).Path.TrimEnd('\')
$originalPath = (Resolve-Path -LiteralPath $original).Path
$originalHash = (Get-FileHash -LiteralPath $originalPath -Algorithm SHA256).Hash
$validated = [System.Collections.Generic.List[object]]::new()

foreach ($duplicate in $duplicates) {
    $resolved = (Resolve-Path -LiteralPath $duplicate).Path

    if (-not $resolved.StartsWith(
        $root + '\',
        [System.StringComparison]::OrdinalIgnoreCase
    )) {
        throw "Path escaped Downloads: $resolved"
    }

    $file = Get-Item -LiteralPath $resolved
    $hash = (Get-FileHash -LiteralPath $resolved -Algorithm SHA256).Hash

    if ($hash -ne $originalHash) {
        throw "Duplicate hash does not match the retained original: $resolved"
    }

    $validated.Add([pscustomobject]@{
        Path = $resolved
        Bytes = $file.Length
        Hash = $hash
    })
}

$validated | Format-Table Path, Bytes, Hash -AutoSize

if (-not $Execute) {
    Write-Host 'Dry run only. Pass -Execute to remove the validated duplicates.'
    exit 0
}

foreach ($item in $validated) {
    Remove-Item -LiteralPath $item.Path -Force
}

$removedBytes = ($validated | Measure-Object Bytes -Sum).Sum
Write-Host "Removed duplicate archives: $($validated.Count)"
Write-Host ('Recovered from duplicates: {0:N1} MB' -f ($removedBytes / 1MB))
