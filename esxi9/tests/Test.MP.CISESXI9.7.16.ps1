function Test-CisEsxi9R7x16 {
    <#
    .SYNOPSIS
    CIS VMware ESXi 9.0 Benchmark v1.0.0 7.16: Virtual machines must remove unnecessary floppy devices.

    .DESCRIPTION
    This test lists the virtual hardware of every virtual machine in scope and fails each VM that has a floppy drive. Remove the device, or exclude a VM that needs it with the CISESXI9.VmFilter setting.
    #>
    [MaesterTest(
        Id           = 'MP.CISESXI9.7.16',
        Title        = 'Virtual machines must remove unnecessary floppy devices',
        Severity     = 'Low',
        Product      = 'vmware-esxi',
        Feature      = 'virtual-machines',
        Area         = 'vm-hardening',
        ResourceType = 'VirtualMachine',
        Mitre        = ('T1091', 'T1052'),
        Control      = ('cis-vmware-esxi-9:7.16'),
        Tag          = ('L1', 'Automated'),
        Service      = 'CISESXI9.vSphere',
        Permission   = ('CISESXI9.vSphere:Role:Read-only'),
        Author       = 'Mynster9361'
    )]
    [CmdletBinding()]
    [OutputType([bool])]
    param()

    Test-CisEsxi9VmDevice -DeviceType @('VirtualFloppy') -Label 'floppy drive'
}
