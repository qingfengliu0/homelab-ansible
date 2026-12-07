#Requires -Version 5.1
[CmdletBinding()]
param(
    [string]$ConfigPath = (Join-Path $PSScriptRoot 'backup.local.psd1')
)

$ErrorActionPreference = 'Stop'

function Resolve-SettingsPath {
    param([string]$Path, [string]$BaseDirectory)

    if ([string]::IsNullOrWhiteSpace($Path)) {
        throw 'FirewallCsv, CredentialFolder, and BackupRootFolder must all be set.'
    }
    if ([IO.Path]::IsPathRooted($Path)) {
        return $Path
    }
    return Join-Path $BaseDirectory $Path
}

function Write-BackupLog {
    param([string]$Message)

    $Line = '{0} {1}' -f [DateTime]::UtcNow.ToString('u'), $Message
    Add-Content -LiteralPath $LogFile -Value $Line -Encoding UTF8
    Write-Host $Line
}

function Get-BackupErrorSummary {
    param([System.Management.Automation.ErrorRecord]$Record)

    $Response = $Record.Exception.Response
    if ($null -ne $Response -and $null -ne $Response.StatusCode) {
        return 'HTTP {0}' -f [int]$Response.StatusCode
    }
    return $Record.Exception.GetType().Name
}

$ResolvedConfig = (Resolve-Path -LiteralPath $ConfigPath).ProviderPath
$ConfigDirectory = Split-Path -Parent $ResolvedConfig
$Config = Import-PowerShellDataFile -LiteralPath $ResolvedConfig
$CsvPath = Resolve-SettingsPath $Config.FirewallCsv $ConfigDirectory
$CredentialFolder = Resolve-SettingsPath $Config.CredentialFolder $ConfigDirectory
$BackupRootFolder = Resolve-SettingsPath $Config.BackupRootFolder $ConfigDirectory
$CopiesToKeep = if ($null -eq $Config.CopiesToKeep) { 20 } else { [int]$Config.CopiesToKeep }
if ($CopiesToKeep -lt 1 -or $CopiesToKeep -gt 1000) {
    throw 'CopiesToKeep must be between 1 and 1000.'
}

$Mail = $Config.Smtp
if ($Mail -and $Mail.Server) {
    if (-not $Mail.From -or -not $Mail.To -or [int]$Mail.Port -lt 1 -or [int]$Mail.Port -gt 65535) {
        throw 'SMTP alerts require a sender, at least one recipient, and a valid port.'
    }
}

$Firewalls = @(Import-Csv -LiteralPath $CsvPath)
if ($Firewalls.Count -eq 0) {
    throw 'Add at least one firewall to the local inventory.'
}

# Validate the entire inventory before opening a session with any device.
$Devices = @{}
foreach ($Firewall in $Firewalls) {
    $Alias = ([string]$Firewall.Alias).Trim()
    $Address = ([string]$Firewall.FirewallHost).Trim()
    if ($Alias -notmatch '^[a-zA-Z0-9][a-zA-Z0-9_-]{0,63}$') {
        throw 'Every device alias must start with a letter or digit and use only letters, digits, hyphens, or underscores.'
    }
    if ($Devices.ContainsKey($Alias)) {
        throw "The inventory contains a duplicate alias: $Alias."
    }

    [Uri]$Endpoint = $null
    if (-not $Address -or
        -not [Uri]::TryCreate("https://$Address", [UriKind]::Absolute, [ref]$Endpoint) -or
        -not $Endpoint.Host -or $Endpoint.UserInfo -or
        $Endpoint.AbsolutePath -ne '/' -or $Endpoint.Query -or $Endpoint.Fragment) {
        throw "Set FirewallHost for $Alias to a hostname or address with an optional port."
    }

    $Devices[$Alias] = $Endpoint.GetLeftPart([UriPartial]::Authority) + '/api/sonicos'
}

$RunId = '{0}-{1}' -f [DateTime]::UtcNow.ToString('yyyyMMddTHHmmssfffZ'), ([Guid]::NewGuid().ToString('N').Substring(0, 8))
$LogFolder = Join-Path $BackupRootFolder '_logs'
$null = New-Item -Path $LogFolder -ItemType Directory -Force
$LogFile = Join-Path $LogFolder ($RunId + '.log')
$Failures = [System.Collections.Generic.List[string]]::new()

foreach ($Alias in $Devices.Keys | Sort-Object) {
    $BaseUri = $Devices[$Alias]
    $Stage = 'credential loading'
    $PartialFile = $null
    $LoggedIn = $false

    try {
        $CredentialPath = Join-Path $CredentialFolder ($Alias + '.clixml')
        $Credential = Import-Clixml -LiteralPath $CredentialPath
        if ($Credential -isnot [PSCredential] -or -not $Credential.UserName -or $Credential.Password.Length -eq 0) {
            throw 'The credential file must contain a populated PSCredential.'
        }

        $BasicAuth = [Convert]::ToBase64String([Text.Encoding]::UTF8.GetBytes(
            ('{0}:{1}' -f $Credential.UserName, $Credential.GetNetworkCredential().Password)
        ))
        $Request = @{
            Headers = @{
                Authorization = "Basic $BasicAuth"
                Accept = 'application/json'
                'X-SONICWALL-API' = 'true'
            }
            ContentType = 'application/json'
            WebSession = New-Object Microsoft.PowerShell.Commands.WebRequestSession
            MaximumRedirection = 0
            UseBasicParsing = $true
            ErrorAction = 'Stop'
        }

        $Stage = 'login'
        Invoke-WebRequest @Request -Uri "$BaseUri/auth" -Method Post | Out-Null
        $LoggedIn = $true

        $Stage = 'configuration export'
        $DeviceFolder = Join-Path $BackupRootFolder $Alias
        $null = New-Item -Path $DeviceFolder -ItemType Directory -Force
        $BackupName = '{0}-{1}.exp' -f $Alias, $RunId
        $BackupFile = Join-Path $DeviceFolder $BackupName
        $PartialFile = $BackupFile + '.partial'
        Invoke-WebRequest @Request -Uri "$BaseUri/export/current-config/exp" -Method Get -OutFile $PartialFile

        $Stage = 'export file validation'
        if (-not (Test-Path -LiteralPath $PartialFile -PathType Leaf) -or (Get-Item -LiteralPath $PartialFile).Length -lt 1024) {
            throw 'The exported file was missing or smaller than 1024 bytes.'
        }
        Move-Item -LiteralPath $PartialFile -Destination $BackupFile
        Write-BackupLog "[$Alias] Exported $BackupName."

        $Stage = 'backup retention'
        $ManagedNames = '^{0}-\d{{8}}T\d{{9}}Z-[0-9a-f]{{8}}\.exp$' -f [regex]::Escape($Alias)
        $OldBackups = Get-ChildItem -LiteralPath $DeviceFolder -File |
            Where-Object Name -match $ManagedNames |
            Sort-Object Name -Descending |
            Select-Object -Skip $CopiesToKeep

        foreach ($OldBackup in $OldBackups) {
            Remove-Item -LiteralPath $OldBackup.FullName
            Write-BackupLog "[$Alias] Pruned $($OldBackup.Name)."
        }
    }
    catch {
        $Summary = "[$Alias] Failed during $Stage ($(Get-BackupErrorSummary $_))."
        $Failures.Add($Summary)
        Write-BackupLog $Summary
    }
    finally {
        if ($PartialFile -and (Test-Path -LiteralPath $PartialFile)) {
            Remove-Item -LiteralPath $PartialFile -ErrorAction SilentlyContinue
        }
        if ($LoggedIn) {
            try {
                Invoke-WebRequest @Request -Uri "$BaseUri/auth" -Method Delete | Out-Null
            }
            catch {
                Write-BackupLog "[$Alias] API session logout failed ($(Get-BackupErrorSummary $_))."
            }
        }
    }
}

Write-BackupLog ('Finished. {0} of {1} devices reported a failure.' -f $Failures.Count, $Devices.Count)
if ($Failures.Count -eq 0) {
    exit 0
}

if ($Mail -and $Mail.Server) {
    $MailParameters = @{
        SmtpServer = $Mail.Server
        Port = [int]$Mail.Port
        UseSsl = [bool]$Mail.UseSsl
        From = $Mail.From
        To = [string[]]$Mail.To
        Subject = 'SonicWall backup failed'
        Body = $Failures -join [Environment]::NewLine
        ErrorAction = 'Stop'
    }
    try {
        Send-MailMessage @MailParameters
    }
    catch {
        Write-BackupLog "Failed to send the SMTP alert ($(Get-BackupErrorSummary $_))."
    }
}
exit 1
