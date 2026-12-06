function Test-CisEsxi8R2x12 {
    <#
    .SYNOPSIS
    CIS VMware ESXi 8.0 Benchmark v1.4.0 2.12: Host must enable volatile key destruction.

    .DESCRIPTION
    This test reads the advanced setting Mem.MemEagerZero on every ESXi host in scope and passes when it is 1.
    #>
    [MaesterTest(
        Id           = 'MP.CISESXI8.2.12',
        Title        = 'Host must enable volatile key destruction',
        Severity     = 'Low',
        Product      = 'vmware-esxi',
        Feature      = 'base',
        Area         = 'memory',
        ResourceType = 'Host',
        Mitre        = ('T1005', 'T1552'),
        Control      = ('cis-vmware-esxi-8:2.12'),
        Tag          = ('L2', 'Manual'),
        Service      = 'CISESXI8.vSphere',
        Permission   = ('CISESXI8.vSphere:Role:Read-only'),
        Author       = 'Mynster9361'
    )]
    [CmdletBinding()]
    [OutputType([bool])]
    param()

    Test-CisEsxi8HostAdvancedSetting -Name 'Mem.MemEagerZero' -Operator eq -ExpectedValue 1 -Expected 'is 1'
}
