function Test-CisEsxi8R7x5 {
    <#
    .SYNOPSIS
    CIS VMware ESXi 8.0 Benchmark v1.4.0 7.5: Virtual machines must be configured to lock when the last console connection is closed.

    .DESCRIPTION
    This test reads the advanced setting tools.guest.desktop.autolock of every virtual machine in scope and passes when it is TRUE. A VM that does not set it fails.
    #>
    [MaesterTest(
        Id           = 'MP.CISESXI8.7.5',
        Title        = 'Virtual machines must be configured to lock when the last console connection is closed',
        Severity     = 'Medium',
        Product      = 'vmware-esxi',
        Feature      = 'virtual-machines',
        Area         = 'vm-hardening',
        ResourceType = 'VirtualMachine',
        Mitre        = ('T1563'),
        Control      = ('cis-vmware-esxi-8:7.5'),
        Tag          = ('L1', 'Manual'),
        Service      = 'CISESXI8.vSphere',
        Permission   = ('CISESXI8.vSphere:Role:Read-only'),
        Author       = 'Mynster9361'
    )]
    [CmdletBinding()]
    [OutputType([bool])]
    param()

    Test-CisEsxi8VmSetting -Name 'tools.guest.desktop.autolock' -Operator eq -ExpectedValue $true -Expected 'is TRUE'
}
