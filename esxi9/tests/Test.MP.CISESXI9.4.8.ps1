function Test-CisEsxi9R4x8 {
    <#
    .SYNOPSIS
    CIS VMware ESXi 9.0 Benchmark v1.0.0 4.8: Host must store one week of audit records.

    .DESCRIPTION
    This test reads Syslog.global.auditRecord.storageCapacity on every ESXi host in scope and passes when it is at least MinimumMiB (default 100 MiB, the value of the VMware Security Configuration Guide). Seven days of records can need more on a busy host; set MinimumMiB in TestSettings.
    #>
    [MaesterTest(
        Id           = 'MP.CISESXI9.4.8',
        Title        = 'Host must store one week of audit records',
        Severity     = 'Low',
        Product      = 'vmware-esxi',
        Feature      = 'logging',
        Area         = 'logging',
        ResourceType = 'Host',
        Mitre        = ('T1070'),
        Control      = ('cis-vmware-esxi-9:4.8'),
        Tag          = ('L1', 'Manual'),
        Service      = 'CISESXI9.vSphere',
        Permission   = ('CISESXI9.vSphere:Role:Read-only'),
        Author       = 'Mynster9361'
    )]
    [CmdletBinding()]
    [OutputType([bool])]
    param(
        # The smallest accepted local audit record storage in MiB. Size it to hold at least seven days of audit records.
        [int] $MinimumMiB = 100
    )

    Test-CisEsxi9HostAdvancedSetting -Name 'Syslog.global.auditRecord.storageCapacity' -Operator ge -ExpectedValue $MinimumMiB -Expected "is $MinimumMiB MiB or more"
}
