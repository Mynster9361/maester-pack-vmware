function Test-CisEsxi8R3x3 {
    <#
    .SYNOPSIS
    CIS VMware ESXi 8.0 Benchmark v1.4.0 3.3: Host must deactivate the ESXi Managed Object Browser (MOB).

    .DESCRIPTION
    This test reads the advanced setting Config.HostAgent.plugins.solo.enableMob on every ESXi host in scope and passes when it is false.
    #>
    [MaesterTest(
        Id           = 'MP.CISESXI8.3.3',
        Title        = 'Host must deactivate the ESXi Managed Object Browser (MOB)',
        Severity     = 'High',
        Product      = 'vmware-esxi',
        Feature      = 'management',
        Area         = 'attack-surface',
        ResourceType = 'Host',
        Mitre        = ('T1190', 'T1082'),
        Control      = ('cis-vmware-esxi-8:3.3'),
        Tag          = ('L1', 'Automated'),
        Service      = 'CISESXI8.vSphere',
        Permission   = ('CISESXI8.vSphere:Role:Read-only'),
        Author       = 'Mynster9361'
    )]
    [CmdletBinding()]
    [OutputType([bool])]
    param()

    Test-CisEsxi8HostAdvancedSetting -Name 'Config.HostAgent.plugins.solo.enableMob' -Operator eq -ExpectedValue $false -Expected 'is false'
}
