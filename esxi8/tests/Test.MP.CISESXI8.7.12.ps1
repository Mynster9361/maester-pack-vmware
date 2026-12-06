function Test-CisEsxi8R7x12 {
    <#
    .SYNOPSIS
    CIS VMware ESXi 8.0 Benchmark v1.4.0 7.12: Virtual machines must remove unnecessary USB/XHCI devices.

    .DESCRIPTION
    This test lists the virtual hardware of every virtual machine in scope and fails each VM that has a USB controller or device. Remove the device, or exclude a VM that needs it with the CISESXI8.VmFilter setting.
    #>
    [MaesterTest(
        Id           = 'MP.CISESXI8.7.12',
        Title        = 'Virtual machines must remove unnecessary USB/XHCI devices',
        Severity     = 'Low',
        Product      = 'vmware-esxi',
        Feature      = 'virtual-machines',
        Area         = 'vm-hardening',
        ResourceType = 'VirtualMachine',
        Mitre        = ('T1200', 'T1091', 'T1052'),
        Control      = ('cis-vmware-esxi-8:7.12'),
        Tag          = ('L1', 'Automated'),
        Service      = 'CISESXI8.vSphere',
        Permission   = ('CISESXI8.vSphere:Role:Read-only'),
        Author       = 'Mynster9361'
    )]
    [CmdletBinding()]
    [OutputType([bool])]
    param()

    Test-CisEsxi8VmDevice -DeviceType @('VirtualUSBController', 'VirtualUSBXHCIController', 'VirtualUSB') -Label 'USB controller or device'
}
