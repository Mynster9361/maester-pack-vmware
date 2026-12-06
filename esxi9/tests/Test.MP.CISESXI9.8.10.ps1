function Test-CisEsxi9R8x10 {
    <#
    .SYNOPSIS
    CIS VMware ESXi 9.0 Benchmark v1.0.0 8.10: VMware Tools must deactivate Guest Store Upgrade operations unless required.

    .DESCRIPTION
    This recommendation cannot be fully checked through the vSphere API, so the test asks for a manual review. The setting lives in the guest operating system's VMware Tools configuration (tools.conf), which vCenter Server cannot read. Check it in each guest with vmware-toolbox-cmd (or VMwareToolboxCmd.exe), or through your guest configuration management.
    #>
    [MaesterTest(
        Id           = 'MP.CISESXI9.8.10',
        Title        = 'VMware Tools must deactivate Guest Store Upgrade operations unless required',
        Severity     = 'Medium',
        Product      = 'vmware-esxi',
        Feature      = 'vmware-tools',
        Area         = 'vm-hardening',
        ResourceType = 'VirtualMachine',
        Mitre        = ('T1675', 'T1105'),
        Control      = ('cis-vmware-esxi-9:8.10'),
        Tag          = ('L1', 'Manual'),
        Service      = 'CISESXI9.vSphere',
        Permission   = ('CISESXI9.vSphere:Role:Read-only'),
        Author       = 'Mynster9361'
    )]
    [CmdletBinding()]
    [OutputType([bool])]
    param()

    Add-CisEsxi9ManualReview -Reason 'The setting lives in the guest operating system''s VMware Tools configuration (tools.conf), which vCenter Server cannot read. Check it in each guest with `vmware-toolbox-cmd` (or `VMwareToolboxCmd.exe`), or through your guest configuration management.'
}
