function Test-CisEsxi9R3x3 {
    <#
    .SYNOPSIS
    CIS VMware ESXi 9.0 Benchmark v1.0.0 3.3: Host must deactivate the ESXi Managed Object Browser (MOB).

    .DESCRIPTION
    This test reads the advanced setting Config.HostAgent.plugins.solo.enableMob on every ESXi host in scope and passes when it is false.
    #>
    [MaesterTest(
        Id           = 'MP.CISESXI9.3.3',
        Title        = 'Host must deactivate the ESXi Managed Object Browser (MOB)',
        Severity     = 'High',
        Product      = 'vmware-esxi',
        Feature      = 'management',
        Area         = 'attack-surface',
        ResourceType = 'Host',
        Mitre        = ('T1190', 'T1082'),
        Control      = ('cis-vmware-esxi-9:3.3'),
        Tag          = ('L1', 'Automated'),
        Service      = 'CISESXI9.vSphere',
        Permission   = ('CISESXI9.vSphere:Role:Read-only'),
        Author       = 'Mynster9361'
    )]
    [CmdletBinding()]
    [OutputType([bool])]
    param()

    Test-CisEsxi9HostAdvancedSetting -Name 'Config.HostAgent.plugins.solo.enableMob' -Operator eq -ExpectedValue $false -Expected 'is false'
}
