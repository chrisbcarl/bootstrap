<#
Given a bunch of folders in -Src, make copies of that tree in -Dst
#>

[CmdletBinding()]
param (
    [Parameter()][string]$Src="./",
    [Parameter(Mandatory=$true)][string]$Dst
)

$cwd = Get-Location
try {
    Set-Location $Src
    $dirs = Get-ChildItem -Path $Src -Directory -Recurse | Resolve-Path -Relative
    Write-Host -ForegroundColor Cyan "Creating $($dirs.Count) dirs..."
    $dirs | ForEach-Object {
        $null = New-Item -ItemType Directory -Path ([IO.Path]::GetFullPath("$Dst/$_")) -ErrorAction SilentlyContinue
    }
    Write-Host -ForegroundColor Cyan "Done"
}
finally {
    Set-Location $cwd
}
