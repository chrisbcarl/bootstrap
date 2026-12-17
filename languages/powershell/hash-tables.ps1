$hash_table = @{
    a=1;
    b=@(
        2, 3, 4
    );
    c=@{
        nested=$true;
    };
    69="a";
}

Write-Host $hash_table.Contains("a")  # works on strings
Write-Host ($hash_table.Keys -contains "a")
Write-Host $hash_table.ContainsKey(69)  # doesnt work sometimes
Write-Host ($hash_table.Keys -contains 69)  # works on anything
Write-Host $hash_table["a"]

Write-Host ($null -eq $hash_table["b"])

$hash_table["d"] = 3.14

$hash_table.Remove('b')


foreach ($item in $hash_table.GetEnumerator()) {
    $Key = $item.Key
    $Value = $item.Value
    Write-Host "$Key - $Value"
}

# WARNING: DO NOT USE!!! correct object properties, but write-host doesn't do anything...
$hash_table | ForEach-Object {
    Write-Host "$($_.Name) - $($_.Value)"
}
