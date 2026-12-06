function Test-CisEsxi9R2x8 {
    <#
    .SYNOPSIS
    CIS VMware ESXi 9.0 Benchmark v1.0.0 2.8: Host must require TPM-based configuration encryption.

    .DESCRIPTION
    This test reads esxcli system settings encryption get on every ESXi host in scope and passes when the mode is TPM.
    #>
    [MaesterTest(
        Id           = 'MP.CISESXI9.2.8',
        Title        = 'Host must require TPM-based configuration encryption',
        Severity     = 'High',
        Product      = 'vmware-esxi',
        Feature      = 'base',
        Area         = 'platform-security',
        ResourceType = 'Host',
        Mitre        = ('T1552', 'T1005'),
        Control      = ('cis-vmware-esxi-9:2.8'),
        Tag          = ('L1', 'Manual'),
        Service      = 'CISESXI9.vSphere',
        Permission   = ('CISESXI9.vSphere:Role:Read-only'),
        Author       = 'Mynster9361'
    )]
    [CmdletBinding()]
    [OutputType([bool])]
    param()

    Test-CisEsxi9HostEsxCli -Command 'system.settings.encryption.get' -Property 'Mode' -Operator eq -ExpectedValue 'TPM' -Expected 'The configuration encryption mode is TPM (`esxcli system settings encryption get` reports Mode: TPM).'
}
