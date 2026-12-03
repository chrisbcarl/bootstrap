<#
Say you've got a folder with 100,000 files in it... wouldn't you like 100 folders of 1000?
#>

[CmdletBinding()]
param (
    [Parameter()][string]$Src="",
    [Parameter()][string]$Dst="",
    [Parameter()][int]$BatchSize=1000
)

$cwd = Get-Location
try {
    Set-Location $Src

    if ([string]::IsNullOrEmpty($Dst)) {$Dst = $Src}

    $files = Get-ChildItem -Path $Src -File | Resolve-Path -Relative
    $file_count = $files.Count
    if ($BatchSize -ge $file_count) {
        Write-Warning "-N $BatchSize > # of files $($file_count)"
        exit 0
    }

    $iterations = [Math]::Floor($file_count / $BatchSize) + 1
    Write-Host -ForegroundColor Cyan "Grouping $($file_count) into $iterations directories of $BatchSize file count in $Dst..."

    for ($i = 0; $i -lt $iterations; $i++) {
        $end_count = ($i + 1) * $BatchSize
        if ($end_count -gt $file_count) {
            $end_count = $file_count - 1
        }
        Write-Host -ForegroundColor Cyan "Batch files[$($i * $BatchSize)..$($end_count)]"

        $sub_files = $files[($i * $BatchSize)..($end_count - 1)]
        $null = New-Item -ItemType Directory "$Dst/group-$BatchSize-$i" -ErrorAction SilentlyContinue
        $sub_files | ForEach-Object {Move-Item -Path "$Src/$_" -Destination "$Dst/group-$BatchSize-$i"}
    }

    Write-Host -ForegroundColor Cyan "Done"
}
finally {
    Set-Location $cwd
}
