function Test-CisEsxi8R7x21 {
    <#
    .SYNOPSIS
    CIS VMware ESXi 8.0 Benchmark v1.4.0 7.21: Virtual machines must deactivate virtual disk shrinking operations.

    .DESCRIPTION
    This test reads the advanced setting isolation.tools.diskShrink.disable of every virtual machine in scope and passes when it is TRUE. A VM that does not set it fails.
    #>
    [MaesterTest(
        Id           = 'MP.CISESXI8.7.21',
        Title        = 'Virtual machines must deactivate virtual disk shrinking operations',
        Severity     = 'Low',
        Product      = 'vmware-esxi',
        Feature      = 'virtual-machines',
        Area         = 'vm-hardening',
        ResourceType = 'VirtualMachine',
        Mitre        = ('T1499'),
        Control      = ('cis-vmware-esxi-8:7.21'),
        Tag          = ('L1', 'Automated'),
        Service      = 'CISESXI8.vSphere',
        Permission   = ('CISESXI8.vSphere:Role:Read-only'),
        Author       = 'Mynster9361'
    )]
    [CmdletBinding()]
    [OutputType([bool])]
    param()

    Test-CisEsxi8VmSetting -Name 'isolation.tools.diskShrink.disable' -Operator eq -ExpectedValue $true -Expected 'is TRUE'
}
