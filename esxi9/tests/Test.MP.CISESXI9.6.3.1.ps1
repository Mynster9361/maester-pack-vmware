function Test-CisEsxi9R6x3x1 {
    <#
    .SYNOPSIS
    CIS VMware ESXi 9.0 Benchmark v1.0.0 6.3.1: Host iSCSI client, if enabled, must employ bidirectional/mutual CHAP authentication.

    .DESCRIPTION
    This test reads the authentication of every iSCSI adapter on the ESXi hosts in scope and passes when each one requires CHAP and mutual CHAP. Hosts without iSCSI adapters pass.
    #>
    [MaesterTest(
        Id           = 'MP.CISESXI9.6.3.1',
        Title        = 'Host iSCSI client, if enabled, must employ bidirectional/mutual CHAP authentication',
        Severity     = 'Medium',
        Product      = 'vmware-esxi',
        Feature      = 'iscsi',
        Area         = 'authentication',
        ResourceType = 'Host',
        Mitre        = ('T1557', 'T1040'),
        Control      = ('cis-vmware-esxi-9:6.3.1'),
        Tag          = ('L1', 'Automated'),
        Service      = 'CISESXI9.vSphere',
        Permission   = ('CISESXI9.vSphere:Role:Read-only'),
        Author       = 'Mynster9361'
    )]
    [CmdletBinding()]
    [OutputType([bool])]
    param()

    $rows = foreach ($h in (Get-CisEsxi9VMHost)) {
        foreach ($hba in @(Get-VMHostHba -VMHost $h -Type IScsi -ErrorAction Stop)) {
            $auth = $hba.ExtensionData.AuthenticationProperties
            $value = "CHAP: $($auth.ChapAuthenticationType); Mutual CHAP: $($auth.MutualChapAuthenticationType)"
            $ok = $auth.ChapAuthEnabled -and $auth.ChapAuthenticationType -eq 'chapRequired' -and $auth.MutualChapAuthenticationType -eq 'chapRequired'
            New-CisEsxi9Row -Name "$($h.Name) / $($hba.Device)" -Value $value -Status $(if ($ok) { 'Pass' } else { 'Fail' })
        }
    }
    Complete-CisEsxi9Check -Rows @($rows) -ObjectType 'iSCSI adapter' -ObjectHeader 'Host / iSCSI adapter' -Expected 'Every iSCSI adapter requires CHAP and mutual (bidirectional) CHAP.' -ValueHeader 'Authentication' -EmptyResult '✅ No iSCSI adapters are configured on the hosts in scope, so this recommendation does not apply.'
}
