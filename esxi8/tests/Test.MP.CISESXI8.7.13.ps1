function Test-CisEsxi8R7x13 {
    <#
    .SYNOPSIS
    CIS VMware ESXi 8.0 Benchmark v1.4.0 7.13: Virtual machines must remove unnecessary serial port devices.

    .DESCRIPTION
    This test lists the virtual hardware of every virtual machine in scope and fails each VM that has a serial port. Remove the device, or exclude a VM that needs it with the CISESXI8.VmFilter setting.
    #>
    [MaesterTest(
        Id           = 'MP.CISESXI8.7.13',
        Title        = 'Virtual machines must remove unnecessary serial port devices',
        Severity     = 'Low',
        Product      = 'vmware-esxi',
        Feature      = 'virtual-machines',
        Area         = 'vm-hardening',
        ResourceType = 'VirtualMachine',
        Mitre        = ('T1611'),
        Control      = ('cis-vmware-esxi-8:7.13'),
        Tag          = ('L1', 'Automated'),
        Service      = 'CISESXI8.vSphere',
        Permission   = ('CISESXI8.vSphere:Role:Read-only'),
        Author       = 'Mynster9361'
    )]
    [CmdletBinding()]
    [OutputType([bool])]
    param()

    Test-CisEsxi8VmDevice -DeviceType @('VirtualSerialPort') -Label 'serial port'
}
