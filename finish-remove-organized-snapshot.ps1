[CmdletBinding()]
param(
    [switch]$Execute
)

$expectedParent = (
    Resolve-Path -LiteralPath 'C:\Users\Owner\Desktop\geminiorganized'
).Path.TrimEnd('\')
$snapshot = Join-Path $expectedParent '_Organized Desktop'

if (-not (Test-Path -LiteralPath $snapshot -PathType Container)) {
    Write-Host 'Snapshot is already absent.'
    exit 0
}

$resolved = (Resolve-Path -LiteralPath $snapshot).Path.TrimEnd('\')

if ((Split-Path -Parent $resolved) -ine $expectedParent) {
    throw "Snapshot parent did not match the approved location: $resolved"
}

if ((Split-Path -Leaf $resolved) -ine '_Organized Desktop') {
    throw "Snapshot name did not match the approved target: $resolved"
}

$item = Get-Item -LiteralPath $resolved -Force
if ($item.Attributes -band [System.IO.FileAttributes]::ReparsePoint) {
    throw 'Refusing to remove a snapshot reparse point.'
}

Write-Host "Validated snapshot: $resolved"

if (-not $Execute) {
    Write-Host 'Dry run only. Pass -Execute to permanently remove it.'
    exit 0
}

$before = Get-CimInstance Win32_LogicalDisk -Filter "DeviceID='C:'"
[System.IO.Directory]::Delete('\\?\' + $resolved, $true)
$after = Get-CimInstance Win32_LogicalDisk -Filter "DeviceID='C:'"

Write-Host 'Snapshot removed: True'
Write-Host ('Recovered: {0:N3} GB' -f (
    ($after.FreeSpace - $before.FreeSpace) / 1GB
))
