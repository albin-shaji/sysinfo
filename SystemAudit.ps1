$Report = "$env:USERPROFILE\Desktop\System_Audit_$(Get-Date -Format 'yyyyMMdd_HHmmss').txt"

function Add-Line {
    param($Text)
    Add-Content -Path $Report -Value $Text
}

"======================================" | Out-File $Report
"COMPLETE SYSTEM AUDIT REPORT" | Add-Content $Report
"Generated: $(Get-Date)" | Add-Content $Report
"======================================" | Add-Content $Report
"" | Add-Content $Report

# SYSTEM
Add-Line "=== SYSTEM INFORMATION ==="

$cs = Get-CimInstance Win32_ComputerSystem
$os = Get-CimInstance Win32_OperatingSystem

Add-Line "Manufacturer : $($cs.Manufacturer)"
Add-Line "Model        : $($cs.Model)"
Add-Line "System Type  : $($cs.SystemType)"
Add-Line "Username     : $env:USERNAME"
Add-Line "Windows      : $($os.Caption)"
Add-Line "Version      : $($os.Version)"
Add-Line "Build        : $($os.BuildNumber)"
Add-Line ""

# BIOS
Add-Line "=== BIOS ==="

$bios = Get-CimInstance Win32_BIOS

Add-Line "Vendor       : $($bios.Manufacturer)"
Add-Line "Version      : $($bios.SMBIOSBIOSVersion)"
Add-Line "Serial No    : $($bios.SerialNumber)"
Add-Line "Release Date : $($bios.ReleaseDate)"
Add-Line ""

# MOTHERBOARD
Add-Line "=== MOTHERBOARD ==="

$board = Get-CimInstance Win32_BaseBoard

Add-Line "Manufacturer : $($board.Manufacturer)"
Add-Line "Product      : $($board.Product)"
Add-Line "Serial       : $($board.SerialNumber)"
Add-Line ""

# CPU
Add-Line "=== CPU ==="

Get-CimInstance Win32_Processor | ForEach-Object {

    Add-Line "Name              : $($_.Name)"
    Add-Line "Manufacturer      : $($_.Manufacturer)"
    Add-Line "Cores             : $($_.NumberOfCores)"
    Add-Line "Logical Processors: $($_.NumberOfLogicalProcessors)"
    Add-Line "Max Clock MHz     : $($_.MaxClockSpeed)"
    Add-Line "L2 Cache KB       : $($_.L2CacheSize)"
    Add-Line "L3 Cache KB       : $($_.L3CacheSize)"
    Add-Line ""
}

# RAM
Add-Line "=== MEMORY MODULES ==="

Get-CimInstance Win32_PhysicalMemory | ForEach-Object {

    Add-Line "Bank Label : $($_.BankLabel)"
    Add-Line "Capacity   : $([Math]::Round($_.Capacity/1GB,2)) GB"
    Add-Line "Speed      : $($_.Speed) MHz"
    Add-Line "Manufacturer: $($_.Manufacturer)"
    Add-Line "Part Number: $($_.PartNumber)"
    Add-Line ""
}

# GPU
Add-Line "=== GRAPHICS ==="

Get-CimInstance Win32_VideoController | ForEach-Object {

    Add-Line "Name        : $($_.Name)"
    Add-Line "Driver Ver  : $($_.DriverVersion)"
    Add-Line "VRAM        : $([Math]::Round($_.AdapterRAM/1GB,2)) GB"
    Add-Line ""
}

# STORAGE
Add-Line "=== STORAGE DEVICES ==="

Get-CimInstance Win32_DiskDrive | ForEach-Object {

    Add-Line "Model       : $($_.Model)"
    Add-Line "Interface   : $($_.InterfaceType)"
    Add-Line "Size        : $([Math]::Round($_.Size/1GB,2)) GB"
    Add-Line "Serial      : $($_.SerialNumber)"
    Add-Line ""
}

# PARTITIONS
Add-Line "=== PARTITIONS ==="

Get-Volume | ForEach-Object {

    Add-Line "Drive       : $($_.DriveLetter)"
    Add-Line "Label       : $($_.FileSystemLabel)"
    Add-Line "FileSystem  : $($_.FileSystem)"
    Add-Line "Size GB     : $([Math]::Round($_.Size/1GB,2))"
    Add-Line "Free GB     : $([Math]::Round($_.SizeRemaining/1GB,2))"
    Add-Line ""
}

# NETWORK
Add-Line "=== NETWORK ADAPTERS ==="

Get-NetAdapter | ForEach-Object {

    Add-Line "Name        : $($_.Name)"
    Add-Line "MAC Address : $($_.MacAddress)"
    Add-Line "Speed       : $($_.LinkSpeed)"
    Add-Line ""
}

# IP
Add-Line "=== IP CONFIGURATION ==="

Get-NetIPAddress |
Where-Object {$_.AddressFamily -eq "IPv4"} |
ForEach-Object {

    Add-Line "$($_.InterfaceAlias) -> $($_.IPAddress)"
}

Add-Line ""

# BATTERY
Add-Line "=== BATTERY ==="

Get-CimInstance Win32_Battery |
ForEach-Object {

    Add-Line "Battery Name : $($_.Name)"
    Add-Line "Status       : $($_.Status)"
}

Add-Line ""

# TPM
Add-Line "=== TPM ==="

try {
    $tpm = Get-Tpm
    Add-Line "TPM Present : $($tpm.TpmPresent)"
    Add-Line "TPM Ready   : $($tpm.TpmReady)"
}
catch {
    Add-Line "TPM Information unavailable"
}

Add-Line ""

# SECURE BOOT
Add-Line "=== SECURE BOOT ==="

try {
    Add-Line "Secure Boot : $(Confirm-SecureBootUEFI)"
}
catch {
    Add-Line "Secure Boot Unsupported"
}

Add-Line ""

# MONITORS
Add-Line "=== MONITORS ==="

Get-CimInstance WmiMonitorID -Namespace root\wmi |
ForEach-Object {

    $name = ($_.UserFriendlyName | ForEach-Object {[char]$_}) -join ''
    Add-Line "Monitor : $name"
}

Add-Line ""

Add-Line "Audit Completed Successfully"
notepad.exe $Report