function Test-CisEsxi9R2x10 {
    <#
    .SYNOPSIS
    CIS VMware ESXi 9.0 Benchmark v1.0.0 2.10: Host must restrict inter-VM transparent page sharing.

    .DESCRIPTION
    This test reads the advanced setting Mem.ShareForceSalting on every ESXi host in scope and passes when it is 2.
    #>
    [MaesterTest(
        Id           = 'MP.CISESXI9.2.10',
        Title        = 'Host must restrict inter-VM transparent page sharing',
        Severity     = 'Medium',
        Product      = 'vmware-esxi',
        Feature      = 'base',
        Area         = 'memory',
        ResourceType = 'Host',
        Mitre        = ('None'),
        Control      = ('cis-vmware-esxi-9:2.10'),
        Tag          = ('L1', 'Automated'),
        Service      = 'CISESXI9.vSphere',
        Permission   = ('CISESXI9.vSphere:Role:Read-only'),
        Author       = 'Mynster9361'
    )]
    [CmdletBinding()]
    [OutputType([bool])]
    param()

    Test-CisEsxi9HostAdvancedSetting -Name 'Mem.ShareForceSalting' -Operator eq -ExpectedValue 2 -Expected 'is 2'
}
