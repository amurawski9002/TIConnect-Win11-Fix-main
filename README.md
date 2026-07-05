# TI Connect Windows 11 Compatibility Fix

A PowerShell tool to apply Windows compatibility settings to TI Connect, allowing legacy calculators like the TI-89 Titanium to work correctly on Windows 11.

> [!IMPORTANT]
> This is an independent community project. It is not affiliated with Texas Instruments. Back up your calculator data before testing legacy software.

## Background
I use a TI-89 Titanium for math and programming, but when I moved to Windows 11, TI Connect started freezing whenever I tried to access the device. I found that applying Windows 8 compatibility and administrator settings to the TI Connect executables fixed the issue, but doing this manually for every file is tedious. I wrote this script to automate that process.

## How it works
The script searches for the TI Connect installation and applies the necessary `WIN8RTM` and `RUNASADMIN` flags to the executables. 

The script is designed to be safe:
- It creates a backup of your original registry settings before making changes.
- It uses exact file paths and does not modify your actual calculator files or drivers.
- It is **idempotent**, meaning you can run it multiple times without causing issues.

## Usage

**Note:** Close TI Connect and all related processes before running the script.

**Preview the changes (no registry writes):**
```powershell
.\Install-TIConnectWin11Fix.ps1 -WhatIf
```

**Apply the fix (Machine-wide):**
```powershell
.\Install-TIConnectWin11Fix.ps1
```

**Apply the fix (Current user only):**
```powershell
.\Install-TIConnectWin11Fix.ps1 -CurrentUser
```

**Use a custom installation path:**
```powershell
.\Install-TIConnectWin11Fix.ps1 -Path 'D:\Applications\TI Connect'
```

**Rollback (Restore original settings):**
```powershell
.\Install-TIConnectWin11Fix.ps1 -Remove
```

## Technical Details
The script updates the following registry key for every `.exe` in the TI Connect directory:

```text
Key:   Software\Microsoft\Windows NT\CurrentVersion\AppCompatFlags\Layers
Name:  C:\path\to\program.exe
Data:  ~ WIN8RTM RUNASADMIN
```

On 64-bit Windows, the machine-wide mode writes to both 64-bit and 32-bit registry views to ensure the legacy 32-bit executables receive the correct settings.

## Testing and Validation
I have verified this script works with my TI-89 Titanium using both Mini-USB and SilverLink connections. While I have run automated tests (Pester) to ensure the script logic is sound, I recommend testing it on your own hardware first.

If the calculator still freezes after running the script, try restarting Windows or check the logs at `%LocalAppData%\TIConnectWin11Fix\install.log`.

## Limitations
- Does not support TI Connect CE.
- Does not install or repair TI drivers.
- Does not fix hardware-level USB or cable failures.

## License
Released under the [MIT License](LICENSE).