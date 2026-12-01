<#
Given a folder with files everywhere in the tree, bring them up to the root level and remove all of the directories
Optionally rename
#>

[CmdletBinding()]
param (
    [Parameter()][string]$Src="./",
    [Parameter()][string]$Dst="./",
    [Parameter()][switch]$Rename
)

$cwd = Get-Location
try {
    Set-Location $Src
    $root_dirs = Get-ChildItem -Path $Src -Directory | Resolve-Path -Relative
    $files = @()
    $root_dirs | ForEach-Object {
        $files += Get-ChildItem -Path $_ -File | Resolve-Path -Relative
    }
    Write-Host -ForegroundColor Cyan "Flattening $($files.Count) files to $Dst..."
    $files | ForEach-Object {
        $basename = [IO.Path]::GetFileName($_)
        $tokens = $_ -split "\\"
        $tokens = $tokens[1..($tokens.Count-2)]
        $new_filename = "$($tokens -join '-')_$basename"
        if ($Rename -or (Test-Path -Path "$Dst\$basename" -ErrorAction SilentlyContinue)) {
            $null = Move-Item -Path $_ -Destination $new_filename -ErrorAction Stop
        } else {
            $null = Move-Item -Path $_ -Destination $Dst -ErrorAction Stop
        }
    }
    $root_dirs | ForEach-Object {Remove-Item -Path $_ -Recurse -ErrorAction Stop}
    Write-Host -ForegroundColor Cyan "Done"
}
finally {
    Set-Location $cwd
}
