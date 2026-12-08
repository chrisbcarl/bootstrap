$lst = @(1, 2, 3)
1 -in $lst
$lst.Contains(1)

# pop an element
$list = 1..5  # auto list builder
$middleIndex = $list.IndexOf(3)
$middleElement = $list[$middleIndex]
# array slicing (NOTE, it is ENDPOINT INCLUSIVE...)
$list = $list[0..($middleIndex - 1)] + $list[($middleIndex + 1)..$($list.Count - 1)]
Write-Host "$middleElement, $list"


# search in array
$ignore = @('.git', 'ignoreme', 'build', 'bin', 'dist', '.venv')
$items = Get-ChildItem -File -Recurse | Where-Object {
    $any = @()
    $dirname = [IO.Path]::GetDirectoryName($_.FullName)
    $relative = ($dirname | Resolve-Path -Relative)
    $tokens = $relative -split '\\'
    $any = $tokens | ForEach-Object {$ignore -Contains $_}
    -Not ($any -contains $true)
}
