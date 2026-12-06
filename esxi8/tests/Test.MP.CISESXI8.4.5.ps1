function Test-CisEsxi8R4x5 {
    <#
    .SYNOPSIS
    CIS VMware ESXi 8.0 Benchmark v1.4.0 4.5: Host must deactivate log filtering.

    .DESCRIPTION
    This test reads the advanced setting Syslog.global.logFiltersEnable on every ESXi host in scope and passes when it is false.
    #>
    [MaesterTest(
        Id           = 'MP.CISESXI8.4.5',
        Title        = 'Host must deactivate log filtering',
        Severity     = 'Medium',
        Product      = 'vmware-esxi',
        Feature      = 'logging',
        Area         = 'logging',
        ResourceType = 'Host',
        Mitre        = ('T1685', 'T1070'),
        Control      = ('cis-vmware-esxi-8:4.5'),
        Tag          = ('L1', 'Manual'),
        Service      = 'CISESXI8.vSphere',
        Permission   = ('CISESXI8.vSphere:Role:Read-only'),
        Author       = 'Mynster9361'
    )]
    [CmdletBinding()]
    [OutputType([bool])]
    param()

    Test-CisEsxi8HostAdvancedSetting -Name 'Syslog.global.logFiltersEnable' -Operator eq -ExpectedValue $false -Expected 'is false'
}
