function Test-CisEsxi8R7x8 {
    <#
    .SYNOPSIS
    CIS VMware ESXi 8.0 Benchmark v1.4.0 7.8: Ensure unauthorized modification and disconnection of devices is disabled.

    .DESCRIPTION
    This test reads the advanced setting isolation.device.edit.disable of every virtual machine in scope and passes when it is TRUE. A VM that does not set it fails.
    #>
    [MaesterTest(
        Id           = 'MP.CISESXI8.7.8',
        Title        = 'Ensure unauthorized modification and disconnection of devices is disabled',
        Severity     = 'Medium',
        Product      = 'vmware-esxi',
        Feature      = 'virtual-machines',
        Area         = 'vm-hardening',
        ResourceType = 'VirtualMachine',
        Mitre        = ('T1200', 'T1091', 'T1052'),
        Control      = ('cis-vmware-esxi-8:7.8'),
        Tag          = ('L1', 'Automated'),
        Service      = 'CISESXI8.vSphere',
        Permission   = ('CISESXI8.vSphere:Role:Read-only'),
        Author       = 'Mynster9361'
    )]
    [CmdletBinding()]
    [OutputType([bool])]
    param()

    Test-CisEsxi8VmSetting -Name 'isolation.device.edit.disable' -Operator eq -ExpectedValue $true -Expected 'is TRUE'
}
