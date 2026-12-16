[CmdletBinding()]
param (
    [Parameter()][int]$N=30,
    [Parameter(Mandatory=$true)][String[]]$InputFilepaths,
    [Parameter()][switch]$Overwrite
)

$InputFilepaths | ForEach-Object {
    $InputFilepath = $_
    $dirname = [IO.Path]::GetDirectoryName($InputFilepath)
    $ext = [IO.Path]::GetExtension($InputFilepath)
    $filename = [IO.Path]::GetFileNameWithoutExtension($InputFilepath)

    $Output = "$dirname\$filename-last-$N-sec$ext"
    $TotalSecs = [int]$(ffprobe -v error -show_entries format=duration -of default=noprint_wrappers=1:nokey=1 'e:\Captures\halo-infinite\reports\Vespidflunky911\2026-12-15 23-46-23.mkv')
    $Start = $TotalSecs - $N

    ffmpeg -i $InputFilepath -ss $Start -t $N $Output

    if ($Overwrite) {Move-Item $Output -Destination $InputFilepath -Force; $Output = $InputFilepath}
    Write-Host -ForegroundColor Green "Output at '$Output'"
}
