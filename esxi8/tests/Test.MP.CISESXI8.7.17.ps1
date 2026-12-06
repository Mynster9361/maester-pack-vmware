function Test-CisEsxi8R7x17 {
    <#
    .SYNOPSIS
    CIS VMware ESXi 8.0 Benchmark v1.4.0 7.17: Virtual machines must deactivate console drag and drop operations.

    .DESCRIPTION
    This test reads the advanced setting isolation.tools.dnd.disable of every virtual machine in scope and passes when it is TRUE or not set. A VM that does not set it passes, because the default is compliant.
    #>
    [MaesterTest(
        Id           = 'MP.CISESXI8.7.17',
        Title        = 'Virtual machines must deactivate console drag and drop operations',
        Severity     = 'Medium',
        Product      = 'vmware-esxi',
        Feature      = 'virtual-machines',
        Area         = 'vm-hardening',
        ResourceType = 'VirtualMachine',
        Mitre        = ('T1105', 'T1048'),
        Control      = ('cis-vmware-esxi-8:7.17'),
        Tag          = ('L1', 'Automated'),
        Service      = 'CISESXI8.vSphere',
        Permission   = ('CISESXI8.vSphere:Role:Read-only'),
        Author       = 'Mynster9361'
    )]
    [CmdletBinding()]
    [OutputType([bool])]
    param()

    Test-CisEsxi8VmSetting -Name 'isolation.tools.dnd.disable' -Operator eq -ExpectedValue $true -MissingIsCompliant -Expected 'is TRUE or not set'
}
