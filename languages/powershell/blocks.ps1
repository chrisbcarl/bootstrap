Write-Host -ForegroundColor Cyan "Demonstrating 'returns'"
$items = Get-ChildItem
$items.Name  # prints to stdout



Write-Host -ForegroundColor Cyan "Demonstrating blocks"
$blockforeach = {
    Write-Host $_
}

$ignore = @('.git', 'ignoreme', 'build', 'bin', 'dist', '.venv')
$items = Get-ChildItem -File -Recurse | Where-Object {
    $any = @()
    $dirname = [IO.Path]::GetDirectoryName($_.FullName)
    $relative = ($dirname | Resolve-Path -Relative)
    $tokens = $relative -split '\\'
    $any = $tokens | ForEach-Object {$ignore -Contains $_}
    -Not ($any -contains $true)  # sort of like a return, only this thing gets evaluated by Where-Object
} | ForEach-Object $blockforeach
