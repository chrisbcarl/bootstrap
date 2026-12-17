$items = @(
    [PSCustomObject]@{
        a = "a"
        b = "b"
        c = "c"
    },
    [PSCustomObject]@{
        a = "1"
        b = "2"
        c = "3"
    },
    [PSCustomObject]@{
        a = "x"
        b = "y"
        c = "z"
    }
    [PSCustomObject]@{
        a = "1x"
        b = "2y"
        c = "3z"
    }
)
$items | Format-Table
