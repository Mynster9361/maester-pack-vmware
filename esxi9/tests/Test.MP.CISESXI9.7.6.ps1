function Test-CisEsxi9R7x6 {
    <#
    .SYNOPSIS
    CIS VMware ESXi 9.0 Benchmark v1.0.0 7.6: Virtual machines must limit console sharing..

    .DESCRIPTION
    This test reads the advanced setting RemoteDisplay.maxConnections of every virtual machine in scope and passes when it is 1. A VM that does not set it fails.
    #>
    [MaesterTest(
        Id           = 'MP.CISESXI9.7.6',
        Title        = 'Virtual machines must limit console sharing.',
        Severity     = 'Medium',
        Product      = 'vmware-esxi',
        Feature      = 'virtual-machines',
        Area         = 'vm-hardening',
        ResourceType = 'VirtualMachine',
        Mitre        = ('T1113', 'T1563'),
        Control      = ('cis-vmware-esxi-9:7.6'),
        Tag          = ('L1', 'Automated'),
        Service      = 'CISESXI9.vSphere',
        Permission   = ('CISESXI9.vSphere:Role:Read-only'),
        Author       = 'Mynster9361'
    )]
    [CmdletBinding()]
    [OutputType([bool])]
    param()

    Test-CisEsxi9VmSetting -Name 'RemoteDisplay.maxConnections' -Operator eq -ExpectedValue 1 -Expected 'is 1'
}
