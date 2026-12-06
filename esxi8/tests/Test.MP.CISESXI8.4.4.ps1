function Test-CisEsxi8R4x4 {
    <#
    .SYNOPSIS
    CIS VMware ESXi 8.0 Benchmark v1.4.0 4.4: Host must set the logging informational level to info.

    .DESCRIPTION
    This test reads the advanced setting Syslog.global.logLevel on every ESXi host in scope and passes when it is info.
    #>
    [MaesterTest(
        Id           = 'MP.CISESXI8.4.4',
        Title        = 'Host must set the logging informational level to info',
        Severity     = 'Medium',
        Product      = 'vmware-esxi',
        Feature      = 'logging',
        Area         = 'logging',
        ResourceType = 'Host',
        Mitre        = ('T1685', 'T1070'),
        Control      = ('cis-vmware-esxi-8:4.4'),
        Tag          = ('L1', 'Manual'),
        Service      = 'CISESXI8.vSphere',
        Permission   = ('CISESXI8.vSphere:Role:Read-only'),
        Author       = 'Mynster9361'
    )]
    [CmdletBinding()]
    [OutputType([bool])]
    param()

    Test-CisEsxi8HostAdvancedSetting -Name 'Syslog.global.logLevel' -Operator eq -ExpectedValue 'info' -Expected 'is info'
}
