@echo off
set /p location=Enter system location: 
set /p pctag=Enter PC tag number: 
powershell -NoProfile -ExecutionPolicy Bypass -Command "$file='%pctag%'.Trim()+'.txt';$out=Join-Path ([Environment]::GetFolderPath('Desktop')) $file;$cpu=(Get-WmiObject Win32_Processor).Name;$ram='{0:N2} GB' -f ((Get-WmiObject Win32_ComputerSystem).TotalPhysicalMemory/1GB);$disk=(Get-WmiObject Win32_DiskDrive | ForEach {$_.Model+' : '+('{0:N2} GB'-f($_.Size/1GB))}) -join \"`n\";$bios=(Get-WmiObject Win32_BIOS).SMBIOSBIOSVersion;$net=(Get-WmiObject Win32_NetworkAdapter | Where {$_.NetEnabled -eq $true} | Select -ExpandProperty Name) -join \"`n\";Set-Content $out ('Location: %location%');Add-Content $out ('PC Tag: %pctag%');Add-Content $out ('CPU: '+$cpu);Add-Content $out ('RAM: '+$ram);Add-Content $out ('BIOS: '+$bios);Add-Content $out 'Disks:';Add-Content $out $disk;Add-Content $out 'Network Cards:';Add-Content $out $net"
echo System information saved on Desktop as %pctag%.txt
pause
