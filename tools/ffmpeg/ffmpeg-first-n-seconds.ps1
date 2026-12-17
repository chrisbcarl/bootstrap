[CmdletBinding()]
param (
    [Parameter(Mandatory=$true)][String[]]$InputFilepaths,
    [Parameter()][int]$N=30,
    [Parameter()][switch]$Overwrite
)

$InputFilepaths | ForEach-Object {
    $InputFilepath = $_
    $dirname = [IO.Path]::GetDirectoryName($InputFilepath)
    $ext = [IO.Path]::GetExtension($InputFilepath)
    $filename = [IO.Path]::GetFileNameWithoutExtension($InputFilepath)

    $Output = "$dirname\$filename-last-$N-sec$ext"

    ffmpeg -i $InputFilepath -to $N $Output

    if ($Overwrite) {Move-Item $Output -Destination $InputFilepath -Force; $Output = $InputFilepath}
    Write-Host -ForegroundColor Green "Output at '$Output'"
}
