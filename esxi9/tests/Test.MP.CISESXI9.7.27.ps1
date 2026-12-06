function Test-CisEsxi9R7x27 {
    <#
    .SYNOPSIS
    CIS VMware ESXi 9.0 Benchmark v1.0.0 7.27: Virtual machines must limit the size of diagnostic logs.

    .DESCRIPTION
    This test reads log.rotateSize of every virtual machine in scope and passes when it is set to 1024000 bytes or less. A VM that does not set it fails.
    #>
    [MaesterTest(
        Id           = 'MP.CISESXI9.7.27',
        Title        = 'Virtual machines must limit the size of diagnostic logs',
        Severity     = 'Low',
        Product      = 'vmware-esxi',
        Feature      = 'virtual-machines',
        Area         = 'vm-hardening',
        ResourceType = 'VirtualMachine',
        Mitre        = ('T1499', 'T1070'),
        Control      = ('cis-vmware-esxi-9:7.27'),
        Tag          = ('L1', 'Automated'),
        Service      = 'CISESXI9.vSphere',
        Permission   = ('CISESXI9.vSphere:Role:Read-only'),
        Author       = 'Mynster9361'
    )]
    [CmdletBinding()]
    [OutputType([bool])]
    param(
        # The largest accepted VM log file size in bytes.
        [int] $MaximumBytes = 1024000
    )

    Test-CisEsxi9VmSetting -Name 'log.rotateSize' -Operator range -ExpectedValue @(1, $MaximumBytes) -Expected "is between 1 and $MaximumBytes bytes"
}
