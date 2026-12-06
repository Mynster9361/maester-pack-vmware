function Test-CisEsxi9R7x10 {
    <#
    .SYNOPSIS
    CIS VMware ESXi 9.0 Benchmark v1.0.0 7.10: Virtual machines must remove unnecessary audio devices.

    .DESCRIPTION
    This test lists the virtual hardware of every virtual machine in scope and fails each VM that has a sound card. Remove the device, or exclude a VM that needs it with the CISESXI9.VmFilter setting.
    #>
    [MaesterTest(
        Id           = 'MP.CISESXI9.7.10',
        Title        = 'Virtual machines must remove unnecessary audio devices',
        Severity     = 'Low',
        Product      = 'vmware-esxi',
        Feature      = 'virtual-machines',
        Area         = 'vm-hardening',
        ResourceType = 'VirtualMachine',
        Mitre        = ('T1123', 'T1611'),
        Control      = ('cis-vmware-esxi-9:7.10'),
        Tag          = ('L1', 'Manual'),
        Service      = 'CISESXI9.vSphere',
        Permission   = ('CISESXI9.vSphere:Role:Read-only'),
        Author       = 'Mynster9361'
    )]
    [CmdletBinding()]
    [OutputType([bool])]
    param()

    Test-CisEsxi9VmDevice -DeviceType @('VirtualSoundCard', 'VirtualEnsoniq1371', 'VirtualHdAudioCard', 'VirtualSoundBlaster16') -Label 'sound card'
}
