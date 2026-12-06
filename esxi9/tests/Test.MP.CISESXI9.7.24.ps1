function Test-CisEsxi9R7x24 {
    <#
    .SYNOPSIS
    CIS VMware ESXi 9.0 Benchmark v1.0.0 7.24: Virtual machines must not be able to obtain host information from the hypervisor.

    .DESCRIPTION
    This test reads the advanced setting tools.guestlib.enableHostInfo of every virtual machine in scope and passes when it is FALSE or not set. A VM that does not set it passes, because the default is compliant.
    #>
    [MaesterTest(
        Id           = 'MP.CISESXI9.7.24',
        Title        = 'Virtual machines must not be able to obtain host information from the hypervisor',
        Severity     = 'Medium',
        Product      = 'vmware-esxi',
        Feature      = 'virtual-machines',
        Area         = 'vm-hardening',
        ResourceType = 'VirtualMachine',
        Mitre        = ('T1082', 'T1497'),
        Control      = ('cis-vmware-esxi-9:7.24'),
        Tag          = ('L1', 'Automated'),
        Service      = 'CISESXI9.vSphere',
        Permission   = ('CISESXI9.vSphere:Role:Read-only'),
        Author       = 'Mynster9361'
    )]
    [CmdletBinding()]
    [OutputType([bool])]
    param()

    Test-CisEsxi9VmSetting -Name 'tools.guestlib.enableHostInfo' -Operator eq -ExpectedValue $false -MissingIsCompliant -Expected 'is FALSE or not set'
}
