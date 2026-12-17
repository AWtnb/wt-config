$ErrorActionPreference = 'Stop'

$source = Join-Path $PSScriptRoot 'LocalState'
$packageDirectory = Join-Path $env:LOCALAPPDATA 'Packages\Microsoft.WindowsTerminal_8wekyb3d8bbwe'
$target = Join-Path $packageDirectory 'LocalState'

if (-not (Test-Path -LiteralPath $source -PathType Container)) {
    throw "Source directory was not found: $source"
}

if (-not (Test-Path -LiteralPath $packageDirectory -PathType Container)) {
    throw "Windows Terminal package directory was not found: $packageDirectory"
}

if (Test-Path -LiteralPath $target) {
    $existingTarget = Get-Item -LiteralPath $target -Force
    if ($existingTarget.Attributes -band [System.IO.FileAttributes]::ReparsePoint) {
        if ($existingTarget.PSIsContainer) {
            [System.IO.Directory]::Delete($target, $false)
        }
        else {
            Remove-Item -LiteralPath $target -Force
        }
    }
    else {
        Remove-Item -LiteralPath $target -Recurse -Force
    }
}

New-Item -ItemType Junction -Path $target -Target $source | Out-Null
Write-Host "Created junction: $target -> $source"
