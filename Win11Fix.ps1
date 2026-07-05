# This script fixes TI Connect for Windows 11
# It finds the TI Connect file and adds the compatibility setting

param(
    [switch]$Remove
)

# 1. Setup the paths
# I found this path in the TI Connect folder
$targetFile = "C:\Program Files (x86)\TI Education\TI Connect\TIConnect.exe"
$registryPath = "HKLM:\Software\Microsoft\Windows NT\CurrentVersion\AppCompatFlags\Layers"
$backupFile = "$PSScriptRoot\backup_settings.txt"

# 2. Check if we are running as Administrator
$currentPrincipal = New-Object Security.Principal.WindowsPrincipal([Security.Principal.WindowsIdentity]::GetCurrent())
if (-not $currentPrincipal.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)) {
    Write-Host "Error: You must run this as Administrator!" -ForegroundColor Red
    exit
}

# 3. The main logic
if ($Remove) {
    # --- REMOVE MODE ---
    Write-Host "Trying to undo the fix..." -ForegroundColor Cyan

    if (Test-Path $backupFile) {
        # Read the old path from our backup file
        $oldPath = Get-Content $backupFile
        
        if (Test-Path $registryPath) {
            # Remove the setting from the registry
            Remove-ItemProperty -Path $registryPath -Name $oldPath -ErrorAction SilentlyContinue
            Write-Host "Successfully removed the setting for $oldPath" -ForegroundColor Green
        }
        
        # Delete the backup file when done
        Remove-Item $backupFile
        Write-Host "Backup file deleted." -ForegroundColor Green
    } else {
        Write-Host "No backup file found. Nothing to undo." -ForegroundColor Yellow
    }
} 
else {
    # --- INSTALL MODE ---
    Write-Host "Starting the fix..." -ForegroundColor Cyan

    if (Test-Path $targetFile) {
        # Before we change anything, save the current registry value to a text file
        # This way we can undo it later if something goes wrong
        $currentValue = (Get-ItemProperty -Path $registryPath -Name $targetFile -ErrorAction SilentlyContinue).$targetFile
        
        if ($null -eq $currentValue) {
            $currentValue = "NONE"
        }
        
        # Save the old path and value to our backup file
        $currentValue | Out-File $backupFile
        Write-Host "Backup created in $backupFile" -ForegroundColor Gray

        # Now apply the fix
        $fixValue = "~ WIN8RTM RUNASADMIN"
        Set-ItemProperty -Path $registryPath -Name $targetFile -Value $fixValue
        
        Write-Host "Done! The fix has been applied to $targetFile" -ForegroundColor Green
        Write-Host "If you need to undo this, run: .\Install-TIConnectWin11Fix.ps1 -Remove" -ForegroundColor White
    } 
    else {
        Write-Host "Error: Could not find TI Connect at $targetFile" -ForegroundColor Red
        Write-Host "Please check if it is installed correctly." -ForegroundColor Yellow
    }
}
