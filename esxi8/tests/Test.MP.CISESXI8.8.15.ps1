function Test-CisEsxi8R8x15 {
    <#
    .SYNOPSIS
    CIS VMware ESXi 8.0 Benchmark v1.4.0 8.15: VMware Tools must deactivate Guest Operations unless required.

    .DESCRIPTION
    This recommendation cannot be fully checked through the vSphere API, so the test asks for a manual review. The setting lives in the guest operating system's VMware Tools configuration (tools.conf), which vCenter Server cannot read. Check it in each guest with vmware-toolbox-cmd (or VMwareToolboxCmd.exe), or through your guest configuration management.
    #>
    [MaesterTest(
        Id           = 'MP.CISESXI8.8.15',
        Title        = 'VMware Tools must deactivate Guest Operations unless required',
        Severity     = 'High',
        Product      = 'vmware-esxi',
        Feature      = 'vmware-tools',
        Area         = 'vm-hardening',
        ResourceType = 'VirtualMachine',
        Mitre        = ('T1675', 'T1059'),
        Control      = ('cis-vmware-esxi-8:8.15'),
        Tag          = ('L2', 'Manual'),
        Service      = 'CISESXI8.vSphere',
        Permission   = ('CISESXI8.vSphere:Role:Read-only'),
        Author       = 'Mynster9361'
    )]
    [CmdletBinding()]
    [OutputType([bool])]
    param()

    Add-CisEsxi8ManualReview -Reason 'The setting lives in the guest operating system''s VMware Tools configuration (tools.conf), which vCenter Server cannot read. Check it in each guest with `vmware-toolbox-cmd` (or `VMwareToolboxCmd.exe`), or through your guest configuration management.'
}
