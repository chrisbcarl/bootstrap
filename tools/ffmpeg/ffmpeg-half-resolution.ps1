[CmdletBinding()]
param (
    [Parameter(Mandatory=$true)][String[]]$InputFilepaths,
    [Parameter()][switch]$Overwrite
)

$InputFilepaths | ForEach-Object {
    $InputFilepath = $_
    $dirname = [IO.Path]::GetDirectoryName($InputFilepath)
    $ext = [IO.Path]::GetExtension($InputFilepath)
    $filename = [IO.Path]::GetFileNameWithoutExtension($InputFilepath)

    $Output = "$dirname\$filename-smol$ext"
    ffmpeg -i $InputFilepath -vf "scale=iw/2:ih/2" -c:v libx264 -crf 23 -preset medium -c:a copy $Output

    if ($Overwrite) {Move-Item $Output -Destination $InputFilepath -Force; $Output = $InputFilepath}
    Write-Host -ForegroundColor Green "Output at '$Output'"
}
