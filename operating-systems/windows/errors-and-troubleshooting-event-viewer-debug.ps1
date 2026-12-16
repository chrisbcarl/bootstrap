'0x{0:X8}' -f -1073741819
certutil -error 0xC0000005

Get-WinEvent -FilterHashtable @{LogName='Application'; Id=1000; ProviderName='Application Error'} -MaxEvents 3 | Format-List TimeCreated, Message
