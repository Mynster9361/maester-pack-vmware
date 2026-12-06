function Test-CisEsxi8R7x26 {
    <#
    .SYNOPSIS
    CIS VMware ESXi 8.0 Benchmark v1.4.0 7.26: Virtual machines must limit the number of retained diagnostic logs.

    .DESCRIPTION
    This test reads log.keepOld of every virtual machine in scope and passes when it is set to 10 or less. A VM that does not set it fails.
    #>
    [MaesterTest(
        Id           = 'MP.CISESXI8.7.26',
        Title        = 'Virtual machines must limit the number of retained diagnostic logs',
        Severity     = 'Low',
        Product      = 'vmware-esxi',
        Feature      = 'virtual-machines',
        Area         = 'vm-hardening',
        ResourceType = 'VirtualMachine',
        Mitre        = ('T1499', 'T1070'),
        Control      = ('cis-vmware-esxi-8:7.26'),
        Tag          = ('L1', 'Automated'),
        Service      = 'CISESXI8.vSphere',
        Permission   = ('CISESXI8.vSphere:Role:Read-only'),
        Author       = 'Mynster9361'
    )]
    [CmdletBinding()]
    [OutputType([bool])]
    param(
        # The highest accepted number of retained VM log files.
        [int] $MaximumLogs = 10
    )

    Test-CisEsxi8VmSetting -Name 'log.keepOld' -Operator range -ExpectedValue @(1, $MaximumLogs) -Expected "is between 1 and $MaximumLogs"
}
