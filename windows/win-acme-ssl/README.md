# win-acme certificate installation for RD Gateway

A PowerShell hook that applies a renewed TLS certificate to the local Windows RD Gateway. win-acme writes the certificate and its private key to the machine Personal store and passes the certificate thumbprint to the hook. The hook checks for a private key and current validity before changing the gateway binding.

This example includes a hook for RD Gateway and the built-in win-acme setup for IIS websites.

## Configure the RD Gateway hook

1. On a Windows Server test gateway, install win-acme in a permanent directory. Use elevated Windows PowerShell 5.1 and confirm that the RD Gateway role and `RemoteDesktopServices` module are available.
2. Copy `Install-RDGatewayCertificate.ps1` to a permanent path writable only by trusted administrators. In win-acme, create a renewal using full options and select the real hostname and the validation method you use for that hostname.
3. Choose the Windows Certificate Store plugin and its machine-level **My** (Personal) store. Keep existing certificates available during the rollout so you can reselect the previous certificate if needed.
4. Choose the **Start external script or program** installation step. Give it the local path to the PowerShell script and the parameter `{CertThumbprint}`. Add `-RestartGateway` when the scheduled renewal runs in a maintenance window, since restarting `TSGateway` can interrupt sessions.
5. Confirm that the renewal task runs as an account with the permissions to read the machine store, update the local RD Gateway binding, and restart the service when configured.

These are the store and installation arguments for an unattended configuration. Add them to the `wacs.exe` command with your source and validation options.

```text
--store certificatestore --certificatestore My --keepexisting --installation script --script "C:\ProgramData\Homelab\Install-RDGatewayCertificate.ps1" --scriptparameters "'{CertThumbprint}'"
```

## Check the binding

Use the thumbprint of an existing, currently valid test certificate in the machine Personal store to preview an update on the test gateway.

```powershell
.\Install-RDGatewayCertificate.ps1 -CertificateThumbprint '0000000000000000000000000000000000000000' -RestartGateway -WhatIf
```

Replace the placeholder with the test certificate's thumbprint. After an actual renewal, confirm the selected certificate in RD Gateway Manager and test a connection from an RD client that trusts the issuing CA. Use the previously installed valid certificate in RD Gateway Manager if you need to roll back the binding.

## Install into IIS

Use the built-in IIS installation plugin for websites served by IIS on the win-acme host. In full options, select the IIS source and choose the site and host binding you want to cover. Select the Windows Certificate Store and IIS installation plugins. If you used a manual source, choose the destination IIS site for any new bindings.

The unattended equivalents below use example site ID `1` and an example host. Replace both and supply the validation options for your site.

```text
--source iis --siteid 1 --host web.example.com --store certificatestore --installation iis --installationsiteid 1
```

IIS bindings that use the previous certificate can move to the renewed certificate together. Review the host names, site and port in IIS Manager, then test the HTTPS URL with a client that trusts the issuing CA.

- [win-acme setup](https://www.win-acme.com/manual/getting-started)
- [Windows Certificate Store plugin](https://www.win-acme.com/reference/plugins/store/certificatestore)
- [Script installation plugin and placeholders](https://www.win-acme.com/reference/plugins/installation/script)
- [IIS source filters](https://www.win-acme.com/reference/plugins/source/iis)
- [IIS installation plugin](https://www.win-acme.com/reference/plugins/installation/iis)
