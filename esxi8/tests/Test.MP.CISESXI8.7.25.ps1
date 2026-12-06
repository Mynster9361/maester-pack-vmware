function Test-CisEsxi8R7x25 {
    <#
    .SYNOPSIS
    CIS VMware ESXi 8.0 Benchmark v1.4.0 7.25: Virtual machines must enable diagnostic logging.

    .DESCRIPTION
    This test reads the advanced setting logging of every virtual machine in scope and passes when it is TRUE or not set. A VM that does not set it passes, because the default is compliant.
    #>
    [MaesterTest(
        Id           = 'MP.CISESXI8.7.25',
        Title        = 'Virtual machines must enable diagnostic logging',
        Severity     = 'Medium',
        Product      = 'vmware-esxi',
        Feature      = 'virtual-machines',
        Area         = 'vm-hardening',
        ResourceType = 'VirtualMachine',
        Mitre        = ('T1070'),
        Control      = ('cis-vmware-esxi-8:7.25'),
        Tag          = ('L1', 'Manual'),
        Service      = 'CISESXI8.vSphere',
        Permission   = ('CISESXI8.vSphere:Role:Read-only'),
        Author       = 'Mynster9361'
    )]
    [CmdletBinding()]
    [OutputType([bool])]
    param()

    Test-CisEsxi8VmSetting -Name 'logging' -Operator eq -ExpectedValue $true -MissingIsCompliant -Expected 'is TRUE or not set'
}
