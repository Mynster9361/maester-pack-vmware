function Test-CisEsxi9R4x6 {
    <#
    .SYNOPSIS
    CIS VMware ESXi 9.0 Benchmark v1.0.0 4.6: Host must enable audit record logging.

    .DESCRIPTION
    This test reads the advanced setting Syslog.global.auditRecord.storageEnable on every ESXi host in scope and passes when it is true.
    #>
    [MaesterTest(
        Id           = 'MP.CISESXI9.4.6',
        Title        = 'Host must enable audit record logging',
        Severity     = 'Medium',
        Product      = 'vmware-esxi',
        Feature      = 'logging',
        Area         = 'logging',
        ResourceType = 'Host',
        Mitre        = ('T1685.004', 'T1070'),
        Control      = ('cis-vmware-esxi-9:4.6'),
        Tag          = ('L1', 'Manual'),
        Service      = 'CISESXI9.vSphere',
        Permission   = ('CISESXI9.vSphere:Role:Read-only'),
        Author       = 'Mynster9361'
    )]
    [CmdletBinding()]
    [OutputType([bool])]
    param()

    Test-CisEsxi9HostAdvancedSetting -Name 'Syslog.global.auditRecord.storageEnable' -Operator eq -ExpectedValue $true -Expected 'is true'
}
