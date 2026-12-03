# Defender-Exclusion-Cleaner
A lightweight Windows batch script that backs up and removes Microsoft Defender exclusions, including registry-based policy exclusions, paths, processes, file extensions, and IP addresses.

# Defender Exclusion Cleaner

A simple Windows batch script that backs up and removes Microsoft Defender exclusions.

## Requirements

- Windows 10 or Windows 11
- Microsoft Defender available
- Administrator privileges

## How to use

1. Download or clone this repository.
2. Locate `Defender-Exclusion-Cleaner.bat`.
3. Right-click the `.bat` file.
4. Select **Run as administrator**.
5. The script will automatically:
   - Create a backup of the existing Defender exclusion registry keys.
   - Remove registry-based policy exclusions.
   - Remove local path exclusions.
   - Remove process exclusions.
   - Remove file extension exclusions.
   - Remove IP address exclusions.
   - Display the remaining exclusions.

## Backup location

Backups are automatically saved in:

`C:\ProgramData\Defender-Backup\`

Each execution creates a separate backup folder.

## Important

- All existing exclusions are removed, including legitimate application exclusions.
- Microsoft Defender is not disabled.
- Tamper Protection is not bypassed.
- Some exclusions may remain if Windows blocks their removal or another policy recreates them.
- This script does not guarantee malware removal. It only manages Microsoft Defender exclusions.

## Disclaimer

Use this script at your own risk. Always review the backup files before making changes to your system.
