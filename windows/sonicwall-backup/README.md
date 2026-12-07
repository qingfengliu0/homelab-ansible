# SonicWall configuration backups

This PowerShell example signs in to the SonicOS API over HTTPS, exports the current configuration as an `.exp` file, checks its size, and signs out. It keeps a configurable number of exports per device and records failures in a run log. An approved SMTP relay can send failure alerts.

## Set up the Windows task host

1. Copy the script and example files to a permanent folder such as `C:\ProgramData\SonicWallBackup`. Grant the account that will run the task access to that folder and the backup destination. Restrict the inventory, credentials, logs, and exported configurations to authorized operators.
2. Use a supported firmware and a management network that can reach the firewall's HTTPS interface. This example uses the original script's HTTP Basic login over TLS and API session. Check that the firmware and your management policy support that login and the configuration export endpoint. Configure Windows to trust the issuing CA and use the name on the firewall's management certificate. [SonicOS API setup](https://www.sonicwall.com/it-it/support/knowledge-base/enable-sonicos-api-in-gen7-and-gen6-firewall-ui/kA1VN0000000NhR0AU)
3. Copy `firewalls.example.csv` to `firewalls.local.csv` and `backup.example.psd1` to `backup.local.psd1`. Replace the example alias and host with your values. `FirewallHost` takes a host and optional HTTPS management port. Use a unique alias for each firewall. Paths in the data file are resolved from the directory containing it.
4. In a PowerShell session running as the future task account **on the Windows task host**, create one credential file per alias. Windows protects the exported credential using DPAPI for that user on that machine. [Microsoft credential export documentation](https://learn.microsoft.com/powershell/module/microsoft.powershell.utility/export-clixml)

Use the actual alias from your local inventory in the credential file name.

```powershell
Set-Location 'C:\ProgramData\SonicWallBackup'
New-Item -ItemType Directory -Path '.\credentials' -Force | Out-Null
Get-Credential -Message 'SonicOS credential for lab-firewall' |
    Export-Clixml -LiteralPath '.\credentials\lab-firewall.clixml'
```

Edit the optional `Smtp` settings in `backup.local.psd1` if you have an approved relay. The built-in mail cmdlet supports the relay settings shown here. Alerts contain the device alias and the failed stage.

## Test and schedule

Run one backup manually while signed in as the task account.

```powershell
.\Backup-Sonicwall.ps1 -ConfigPath '.\backup.local.psd1'
$LASTEXITCODE
```

Look for an `.exp` file under `backups\<alias>` and a log under `backups\_logs`. Exit code `0` means the exports passed the file check. Exit code `1` means a device failed. The script checks that a file at least 1,024 bytes long was written before moving it into the backup folder. Test restores separately on an appropriate device.

In Windows Task Scheduler, create a task under the **same Windows account that exported the credentials**. Choose a weekly trigger and run it whether the account is logged on or logged off. Select **Do not start a new instance** for overlapping runs.

| Action field | Example |
| --- | --- |
| Program | `C:\Windows\System32\WindowsPowerShell\v1.0\powershell.exe` |
| Arguments | `-NoProfile -NonInteractive -File "C:\ProgramData\SonicWallBackup\Backup-Sonicwall.ps1" -ConfigPath "C:\ProgramData\SonicWallBackup\backup.local.psd1"` |
| Start in | `C:\ProgramData\SonicWallBackup` |

Run the new task once from Task Scheduler and check **Last Run Result**, the run log, and the export. Retention runs only after a validated export and applies to files named by this script.
