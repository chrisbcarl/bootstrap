cmd /c copy /b 1.bin+2.bin 3.bin

# https://stackoverflow.com/a/1783725
Get-Content File1.bin,File2.bin -Encoding Byte -Read 512 | Set-Content new.bin -Encoding Byte
