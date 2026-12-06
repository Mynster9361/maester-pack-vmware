function Test-CisEsxi9R2x3 {
    <#
    .SYNOPSIS
    CIS VMware ESXi 9.0 Benchmark v1.0.0 2.3: Host must enable Secure Boot enforcement.

    .DESCRIPTION
    This test reads esxcli system settings encryption get on every ESXi host in scope and passes when Require Secure Boot is true.
    #>
    [MaesterTest(
        Id           = 'MP.CISESXI9.2.3',
        Title        = 'Host must enable Secure Boot enforcement',
        Severity     = 'High',
        Product      = 'vmware-esxi',
        Feature      = 'base',
        Area         = 'platform-security',
        ResourceType = 'Host',
        Mitre        = ('T1553.006', 'T1542', 'T1014'),
        Control      = ('cis-vmware-esxi-9:2.3'),
        Tag          = ('L1', 'Manual'),
        Service      = 'CISESXI9.vSphere',
        Permission   = ('CISESXI9.vSphere:Role:Read-only'),
        Author       = 'Mynster9361'
    )]
    [CmdletBinding()]
    [OutputType([bool])]
    param()

    Test-CisEsxi9HostEsxCli -Command 'system.settings.encryption.get' -Property 'RequireSecureBoot' -Operator eq -ExpectedValue $true -Expected 'Secure Boot enforcement is required (`esxcli system settings encryption get` reports Require Secure Boot: true).'
}
