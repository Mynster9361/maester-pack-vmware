function Test-CisEsxi8R7x4 {
    <#
    .SYNOPSIS
    CIS VMware ESXi 8.0 Benchmark v1.4.0 7.4: Virtual machines should deactivate 3D graphics features when not required.

    .DESCRIPTION
    This test reads the advanced setting mks.enable3d of every virtual machine in scope and passes when it is FALSE or not set. A VM that does not set it passes, because the default is compliant.
    #>
    [MaesterTest(
        Id           = 'MP.CISESXI8.7.4',
        Title        = 'Virtual machines should deactivate 3D graphics features when not required',
        Severity     = 'Low',
        Product      = 'vmware-esxi',
        Feature      = 'virtual-machines',
        Area         = 'vm-hardening',
        ResourceType = 'VirtualMachine',
        Mitre        = ('T1611'),
        Control      = ('cis-vmware-esxi-8:7.4'),
        Tag          = ('L2', 'Automated'),
        Service      = 'CISESXI8.vSphere',
        Permission   = ('CISESXI8.vSphere:Role:Read-only'),
        Author       = 'Mynster9361'
    )]
    [CmdletBinding()]
    [OutputType([bool])]
    param()

    Test-CisEsxi8VmSetting -Name 'mks.enable3d' -Operator eq -ExpectedValue $false -MissingIsCompliant -Expected 'is FALSE or not set'
}
