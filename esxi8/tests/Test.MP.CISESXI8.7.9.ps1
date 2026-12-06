function Test-CisEsxi8R7x9 {
    <#
    .SYNOPSIS
    CIS VMware ESXi 8.0 Benchmark v1.4.0 7.9: Virtual machines must prevent unauthorized connection of devices.

    .DESCRIPTION
    This test reads the advanced setting isolation.device.connectable.disable of every virtual machine in scope and passes when it is TRUE. A VM that does not set it fails.
    #>
    [MaesterTest(
        Id           = 'MP.CISESXI8.7.9',
        Title        = 'Virtual machines must prevent unauthorized connection of devices',
        Severity     = 'Medium',
        Product      = 'vmware-esxi',
        Feature      = 'virtual-machines',
        Area         = 'vm-hardening',
        ResourceType = 'VirtualMachine',
        Mitre        = ('T1200', 'T1091', 'T1052'),
        Control      = ('cis-vmware-esxi-8:7.9'),
        Tag          = ('L1', 'Automated'),
        Service      = 'CISESXI8.vSphere',
        Permission   = ('CISESXI8.vSphere:Role:Read-only'),
        Author       = 'Mynster9361'
    )]
    [CmdletBinding()]
    [OutputType([bool])]
    param()

    Test-CisEsxi8VmSetting -Name 'isolation.device.connectable.disable' -Operator eq -ExpectedValue $true -Expected 'is TRUE'
}
