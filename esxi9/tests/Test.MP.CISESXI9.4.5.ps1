function Test-CisEsxi9R4x5 {
    <#
    .SYNOPSIS
    CIS VMware ESXi 9.0 Benchmark v1.0.0 4.5: Host must deactivate log filtering.

    .DESCRIPTION
    This test reads the advanced setting Syslog.global.logFiltersEnable on every ESXi host in scope and passes when it is false.
    #>
    [MaesterTest(
        Id           = 'MP.CISESXI9.4.5',
        Title        = 'Host must deactivate log filtering',
        Severity     = 'Medium',
        Product      = 'vmware-esxi',
        Feature      = 'logging',
        Area         = 'logging',
        ResourceType = 'Host',
        Mitre        = ('T1685', 'T1070'),
        Control      = ('cis-vmware-esxi-9:4.5'),
        Tag          = ('L1', 'Manual'),
        Service      = 'CISESXI9.vSphere',
        Permission   = ('CISESXI9.vSphere:Role:Read-only'),
        Author       = 'Mynster9361'
    )]
    [CmdletBinding()]
    [OutputType([bool])]
    param()

    Test-CisEsxi9HostAdvancedSetting -Name 'Syslog.global.logFiltersEnable' -Operator eq -ExpectedValue $false -Expected 'is false'
}
