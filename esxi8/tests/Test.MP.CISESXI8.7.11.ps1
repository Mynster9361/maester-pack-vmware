function Test-CisEsxi8R7x11 {
    <#
    .SYNOPSIS
    CIS VMware ESXi 8.0 Benchmark v1.4.0 7.11: Virtual machines must remove unnecessary AHCI devices.

    .DESCRIPTION
    This test lists the virtual hardware of every virtual machine in scope and asks for a review of each VM that has a SATA (AHCI) controller, which may back a required disk or CD/DVD drive.
    #>
    [MaesterTest(
        Id           = 'MP.CISESXI8.7.11',
        Title        = 'Virtual machines must remove unnecessary AHCI devices',
        Severity     = 'Low',
        Product      = 'vmware-esxi',
        Feature      = 'virtual-machines',
        Area         = 'vm-hardening',
        ResourceType = 'VirtualMachine',
        Mitre        = ('T1611'),
        Control      = ('cis-vmware-esxi-8:7.11'),
        Tag          = ('L1', 'Manual'),
        Service      = 'CISESXI8.vSphere',
        Permission   = ('CISESXI8.vSphere:Role:Read-only'),
        Author       = 'Mynster9361'
    )]
    [CmdletBinding()]
    [OutputType([bool])]
    param()

    Test-CisEsxi8VmDevice -DeviceType @('VirtualAHCIController') -Label 'SATA (AHCI) controller' -ReviewOnly
}
