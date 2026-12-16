[CmdletBinding()]
param (
    [Parameter(Mandatory=$true)][String[]]$InputFilepaths
)

$InputFilepaths | ForEach-Object {
    $InputFilepath = $_
    $dirname = [IO.Path]::GetDirectoryName($InputFilepath)
    $ext = [IO.Path]::GetExtension($InputFilepath)
    $filename = [IO.Path]::GetFileNameWithoutExtension($InputFilepath)

    $Output = "$dirname\$filename-smol$ext"
    ffmpeg -i $InputFilepath -vf "scale=iw/2:ih/2" -c:v libx264 -crf 23 -preset medium -c:a copy $Output

    Write-Host -ForegroundColor Green "Output at '$Output'"
}
