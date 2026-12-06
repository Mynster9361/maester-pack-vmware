function Test-CisEsxi9R7x28 {
    <#
    .SYNOPSIS
    CIS VMware ESXi 9.0 Benchmark v1.0.0 7.28: Virtual machines must limit informational messages from the virtual machine to the VMX file.

    .DESCRIPTION
    This test reads tools.setInfo.sizeLimit of every virtual machine in scope and passes when it is 1048576 bytes or less, or not set (the default is 1048576).
    #>
    [MaesterTest(
        Id           = 'MP.CISESXI9.7.28',
        Title        = 'Virtual machines must limit informational messages from the virtual machine to the VMX file',
        Severity     = 'Low',
        Product      = 'vmware-esxi',
        Feature      = 'virtual-machines',
        Area         = 'vm-hardening',
        ResourceType = 'VirtualMachine',
        Mitre        = ('T1499'),
        Control      = ('cis-vmware-esxi-9:7.28'),
        Tag          = ('L1', 'Manual'),
        Service      = 'CISESXI9.vSphere',
        Permission   = ('CISESXI9.vSphere:Role:Read-only'),
        Author       = 'Mynster9361'
    )]
    [CmdletBinding()]
    [OutputType([bool])]
    param(
        # The largest approved size in bytes of the information VMware Tools may write to the VMX file.
        [int] $MaximumBytes = 1048576
    )

    Test-CisEsxi9VmSetting -Name 'tools.setInfo.sizeLimit' -Operator range -ExpectedValue @(1, $MaximumBytes) -MissingIsCompliant -Expected "is between 1 and $MaximumBytes bytes, or not set (default 1048576)"
}
