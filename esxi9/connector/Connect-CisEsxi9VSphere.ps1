function Connect-CisEsxi9VSphere {
    <#
    .SYNOPSIS
    Connects the CIS VMware ESXi 9.0 Benchmark v1.0.0 pack to a vCenter Server or ESXi host with PowerCLI.

    .DESCRIPTION
    Connect-Maester -Service CISESXI9.vSphere calls it. Its parameters come from -ServiceSetting, from
    MAESTER_CISESXI9_VSPHERE_<NAME> environment variables, or from Connections.CISESXI9.vSphere in
    maester-config.json (except Password and CredentialPath, which are never read from the config file).

    Sign-in, in this order:
    - a PowerCLI session that is already open (Connect-VIServer ran earlier in the session) is reused;
    - CredentialPath: a PSCredential saved with Export-Clixml, which Windows encrypts for the current user;
    - User and Password;
    - otherwise PowerCLI asks for the user and password.

    The built-in Read-only role runs most tests. The tests tagged Extended need more (Global.Settings, or the
    Administrator role for 3.22 and 3.23); with a read-only account they ask for a manual review and name the
    privilege. Leave them out with Invoke-Maester -ExcludeTag Extended.

    .EXAMPLE
    Connect-Maester -Service CISESXI9.vSphere -ServiceSetting @{ Server = 'vcenter.contoso.local' }

    .EXAMPLE
    Get-Credential auditor | Export-Clixml "$env:USERPROFILE\.esx01.cred.xml"
    Connect-Maester -Service CISESXI9.vSphere -ServiceSetting @{ Server = 'esx01.contoso.local'; CredentialPath = "$env:USERPROFILE\.esx01.cred.xml"; SkipCertificateCheck = $true }

    .EXAMPLE
    $env:MAESTER_CISESXI9_VSPHERE_PASSWORD = '...'
    Connect-Maester -Service CISESXI9.vSphere -ServiceSetting @{ Server = 'esx01.contoso.local'; User = 'auditor' }
    #>
    [Diagnostics.CodeAnalysis.SuppressMessageAttribute('PSAvoidUsingPlainTextForPassword', '', Justification = 'Maester passes connector settings as strings from -ServiceSetting or an environment variable; CredentialPath is a file path.')]
    [Diagnostics.CodeAnalysis.SuppressMessageAttribute('PSAvoidUsingUsernameAndPasswordParams', '', Justification = 'Maester passes connector settings as strings from -ServiceSetting or an environment variable.')]
    [Diagnostics.CodeAnalysis.SuppressMessageAttribute('PSAvoidGlobalVars', '', Justification = 'PowerCLI keeps its connections in $global:DefaultVIServers.')]
    [CmdletBinding()]
    param(
        # The vCenter Server or ESXi host name.
        [string] $Server,

        # A PSCredential file saved with Export-Clixml. Used instead of User and Password.
        [string] $CredentialPath,

        # The user name, with Password.
        [string] $User,

        # The password. Pass it with -ServiceSetting or MAESTER_CISESXI9_VSPHERE_PASSWORD, never in the config file.
        [string] $Password,

        # The HTTPS port, when not 443.
        [int] $Port = 443,

        # Accept the server certificate without checking it, for a lab with a self-signed certificate.
        [object] $SkipCertificateCheck = $false
    )

    if (-not (Get-Command -Name Connect-VIServer -ErrorAction SilentlyContinue)) {
        throw 'PowerCLI is not installed. Run Install-Module VCF.PowerCLI -Scope CurrentUser (or VMware.PowerCLI) and try again.'
    }

    $viServer = @($global:DefaultVIServers | Where-Object { $_.IsConnected -and (-not $Server -or $_.Name -eq $Server) }) | Select-Object -First 1
    $owned = $false
    if (-not $viServer) {
        if (-not $Server) { throw "Set Server: Connect-Maester -Service CISESXI9.vSphere -ServiceSetting @{ Server = 'vcenter.contoso.local' }" }
        if ($SkipCertificateCheck -eq $true -or "$SkipCertificateCheck" -match '^(?i)(true|1|yes)$') {
            $null = Set-PowerCLIConfiguration -InvalidCertificateAction Ignore -Scope Session -Confirm:$false
        }
        $connect = @{ Server = $Server; Port = $Port; ErrorAction = 'Stop' }
        if ($CredentialPath) {
            $connect.Credential = Import-Clixml -LiteralPath $CredentialPath
        } else {
            if ($User) { $connect.User = $User }
            if ($Password) { $connect.Password = $Password }
        }
        try {
            $viServer = Connect-VIServer @connect
        } catch {
            if ("$($_.Exception.Message)" -match 'Invalid server certificate|trust relationship') {
                throw "The certificate of $Server is not trusted. For a self-signed certificate (a lab), add SkipCertificateCheck = `$true to -ServiceSetting; otherwise install the CA certificate on this computer."
            }
            throw
        }
        $owned = $true
    }
    Set-MtConnectionState -Value @{ Server = $viServer.Name; ViServer = $viServer; Owned = $owned } -Tenant $viServer.Name -Account $viServer.User
}

function Test-CisEsxi9VSphere {
    <#
    .SYNOPSIS
    Returns $true when the pack can read from a vCenter Server or ESXi host. Tests that need CISESXI9.vSphere are skipped otherwise.
    #>
    [Diagnostics.CodeAnalysis.SuppressMessageAttribute('PSAvoidGlobalVars', '', Justification = 'PowerCLI keeps its connections in $global:DefaultVIServers.')]
    [CmdletBinding()]
    [OutputType([bool])]
    param()

    $state = Get-MtConnectionState
    if ($state -and $state.ViServer -and $state.ViServer.IsConnected) { return $true }
    [bool](@($global:DefaultVIServers | Where-Object { $_.IsConnected }).Count -gt 0)
}

function Disconnect-CisEsxi9VSphere {
    <#
    .SYNOPSIS
    Forgets the connection. A PowerCLI session that the connector opened is closed; one that was already open is kept.
    #>
    [CmdletBinding()]
    param()

    $state = Get-MtConnectionState
    if ($state -and $state.Owned -and $state.ViServer -and $state.ViServer.IsConnected) {
        Disconnect-VIServer -Server $state.ViServer -Confirm:$false -ErrorAction SilentlyContinue
    }
    Clear-MtConnectionState
}
