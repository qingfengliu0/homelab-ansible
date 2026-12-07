#Requires -Version 5.1

[CmdletBinding(SupportsShouldProcess)]
param(
    [Parameter(Mandatory, Position = 0)]
    [ValidatePattern('\A[a-fA-F0-9]{40}\z')]
    [string] $CertificateThumbprint,

    [switch] $RestartGateway
)

$thumbprint = $CertificateThumbprint.ToUpperInvariant()
$certificatePath = "Cert:\LocalMachine\My\$thumbprint"
$certificate = Get-Item -LiteralPath $certificatePath -ErrorAction Stop
$now = Get-Date

if (-not $certificate.HasPrivateKey) {
    throw "The renewed certificate does not have a private key in LocalMachine\My."
}

if ($certificate.NotBefore -gt $now -or $certificate.NotAfter -le $now) {
    throw "The renewed certificate is outside its validity period."
}

Import-Module RemoteDesktopServices -ErrorAction Stop

$action = "Bind TLS certificate $thumbprint"
if ($RestartGateway) {
    $action += " and restart TSGateway"
}

if ($PSCmdlet.ShouldProcess('local RD Gateway', $action)) {
    Set-Item -LiteralPath 'RDS:\GatewayServer\SSLCertificate\Thumbprint' -Value $thumbprint -Confirm:$false -ErrorAction Stop

    if ($RestartGateway) {
        Restart-Service -Name TSGateway -Confirm:$false -ErrorAction Stop
    }

    Write-Output "Updated the local RD Gateway TLS binding to $thumbprint."
}
