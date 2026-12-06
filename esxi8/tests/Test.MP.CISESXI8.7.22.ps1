function Test-CisEsxi8R7x22 {
    <#
    .SYNOPSIS
    CIS VMware ESXi 8.0 Benchmark v1.4.0 7.22: Virtual machines must deactivate virtual disk wiping operations.

    .DESCRIPTION
    This test reads the advanced setting isolation.tools.diskWiper.disable of every virtual machine in scope and passes when it is TRUE. A VM that does not set it fails.
    #>
    [MaesterTest(
        Id           = 'MP.CISESXI8.7.22',
        Title        = 'Virtual machines must deactivate virtual disk wiping operations',
        Severity     = 'Low',
        Product      = 'vmware-esxi',
        Feature      = 'virtual-machines',
        Area         = 'vm-hardening',
        ResourceType = 'VirtualMachine',
        Mitre        = ('T1499'),
        Control      = ('cis-vmware-esxi-8:7.22'),
        Tag          = ('L1', 'Automated'),
        Service      = 'CISESXI8.vSphere',
        Permission   = ('CISESXI8.vSphere:Role:Read-only'),
        Author       = 'Mynster9361'
    )]
    [CmdletBinding()]
    [OutputType([bool])]
    param()

    Test-CisEsxi8VmSetting -Name 'isolation.tools.diskWiper.disable' -Operator eq -ExpectedValue $true -Expected 'is TRUE'
}
