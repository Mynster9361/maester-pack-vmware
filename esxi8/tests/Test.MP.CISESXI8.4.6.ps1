function Test-CisEsxi8R4x6 {
    <#
    .SYNOPSIS
    CIS VMware ESXi 8.0 Benchmark v1.4.0 4.6: Host must enable audit record logging.

    .DESCRIPTION
    This test reads the advanced setting Syslog.global.auditRecord.storageEnable on every ESXi host in scope and passes when it is true.
    #>
    [MaesterTest(
        Id           = 'MP.CISESXI8.4.6',
        Title        = 'Host must enable audit record logging',
        Severity     = 'Medium',
        Product      = 'vmware-esxi',
        Feature      = 'logging',
        Area         = 'logging',
        ResourceType = 'Host',
        Mitre        = ('T1685.004', 'T1070'),
        Control      = ('cis-vmware-esxi-8:4.6'),
        Tag          = ('L1', 'Manual'),
        Service      = 'CISESXI8.vSphere',
        Permission   = ('CISESXI8.vSphere:Role:Read-only'),
        Author       = 'Mynster9361'
    )]
    [CmdletBinding()]
    [OutputType([bool])]
    param()

    Test-CisEsxi8HostAdvancedSetting -Name 'Syslog.global.auditRecord.storageEnable' -Operator eq -ExpectedValue $true -Expected 'is true'
}
