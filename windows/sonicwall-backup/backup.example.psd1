@{
    FirewallCsv      = 'firewalls.local.csv'
    CredentialFolder = 'credentials'
    BackupRootFolder = 'backups'
    CopiesToKeep     = 20

    Smtp = @{
        Server = ''
        Port   = 587
        UseSsl = $true
        From   = ''
        To     = @()
    }
}
