function Test-CisEsxi9R7x15 {
    <#
    .SYNOPSIS
    CIS VMware ESXi 9.0 Benchmark v1.0.0 7.15: Virtual machines must remove unnecessary CD/DVD devices.

    .DESCRIPTION
    This test lists the virtual hardware of every virtual machine in scope and fails each VM that has a CD/DVD drive. Remove the device, or exclude a VM that needs it with the CISESXI9.VmFilter setting.
    #>
    [MaesterTest(
        Id           = 'MP.CISESXI9.7.15',
        Title        = 'Virtual machines must remove unnecessary CD/DVD devices',
        Severity     = 'Low',
        Product      = 'vmware-esxi',
        Feature      = 'virtual-machines',
        Area         = 'vm-hardening',
        ResourceType = 'VirtualMachine',
        Mitre        = ('T1091', 'T1052'),
        Control      = ('cis-vmware-esxi-9:7.15'),
        Tag          = ('L2', 'Automated'),
        Service      = 'CISESXI9.vSphere',
        Permission   = ('CISESXI9.vSphere:Role:Read-only'),
        Author       = 'Mynster9361'
    )]
    [CmdletBinding()]
    [OutputType([bool])]
    param()

    Test-CisEsxi9VmDevice -DeviceType @('VirtualCdrom') -Label 'CD/DVD drive'
}
