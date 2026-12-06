function Test-CisEsxi8R7x15 {
    <#
    .SYNOPSIS
    CIS VMware ESXi 8.0 Benchmark v1.4.0 7.15: Virtual machines must remove unnecessary CD/DVD devices.

    .DESCRIPTION
    This test lists the virtual hardware of every virtual machine in scope and fails each VM that has a CD/DVD drive. Remove the device, or exclude a VM that needs it with the CISESXI8.VmFilter setting.
    #>
    [MaesterTest(
        Id           = 'MP.CISESXI8.7.15',
        Title        = 'Virtual machines must remove unnecessary CD/DVD devices',
        Severity     = 'Low',
        Product      = 'vmware-esxi',
        Feature      = 'virtual-machines',
        Area         = 'vm-hardening',
        ResourceType = 'VirtualMachine',
        Mitre        = ('T1091', 'T1052'),
        Control      = ('cis-vmware-esxi-8:7.15'),
        Tag          = ('L2', 'Automated'),
        Service      = 'CISESXI8.vSphere',
        Permission   = ('CISESXI8.vSphere:Role:Read-only'),
        Author       = 'Mynster9361'
    )]
    [CmdletBinding()]
    [OutputType([bool])]
    param()

    Test-CisEsxi8VmDevice -DeviceType @('VirtualCdrom') -Label 'CD/DVD drive'
}
