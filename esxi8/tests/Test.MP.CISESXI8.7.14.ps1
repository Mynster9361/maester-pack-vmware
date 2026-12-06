function Test-CisEsxi8R7x14 {
    <#
    .SYNOPSIS
    CIS VMware ESXi 8.0 Benchmark v1.4.0 7.14: Virtual machines must remove unnecessary parallel port devices.

    .DESCRIPTION
    This test lists the virtual hardware of every virtual machine in scope and fails each VM that has a parallel port. Remove the device, or exclude a VM that needs it with the CISESXI8.VmFilter setting.
    #>
    [MaesterTest(
        Id           = 'MP.CISESXI8.7.14',
        Title        = 'Virtual machines must remove unnecessary parallel port devices',
        Severity     = 'Low',
        Product      = 'vmware-esxi',
        Feature      = 'virtual-machines',
        Area         = 'vm-hardening',
        ResourceType = 'VirtualMachine',
        Mitre        = ('T1611'),
        Control      = ('cis-vmware-esxi-8:7.14'),
        Tag          = ('L1', 'Automated'),
        Service      = 'CISESXI8.vSphere',
        Permission   = ('CISESXI8.vSphere:Role:Read-only'),
        Author       = 'Mynster9361'
    )]
    [CmdletBinding()]
    [OutputType([bool])]
    param()

    Test-CisEsxi8VmDevice -DeviceType @('VirtualParallelPort') -Label 'parallel port'
}
