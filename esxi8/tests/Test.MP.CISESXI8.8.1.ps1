function Test-CisEsxi8R8x1 {
    <#
    .SYNOPSIS
    CIS VMware ESXi 8.0 Benchmark v1.4.0 8.1: VMware Tools must be a version that has not reached End of General Support status.

    .DESCRIPTION
    This test reads the VMware Tools version status that vCenter Server reports for every virtual machine in scope. It fails versions reported as too old or blocklisted, and asks for a review of guests that manage their own tools (open-vm-tools) or have none running.
    #>
    [MaesterTest(
        Id           = 'MP.CISESXI8.8.1',
        Title        = 'VMware Tools must be a version that has not reached End of General Support status',
        Severity     = 'High',
        Product      = 'vmware-esxi',
        Feature      = 'vmware-tools',
        Area         = 'patching',
        ResourceType = 'VirtualMachine',
        Mitre        = ('T1210', 'T1068', 'T1611'),
        Control      = ('cis-vmware-esxi-8:8.1'),
        Tag          = ('L1', 'Manual'),
        Service      = 'CISESXI8.vSphere',
        Permission   = ('CISESXI8.vSphere:Role:Read-only'),
        Author       = 'Mynster9361'
    )]
    [CmdletBinding()]
    [OutputType([bool])]
    param()

    Test-CisEsxi8VmCheck -GetValue { param($vm) "$($vm.Guest.ToolsVersionStatus2) ($($vm.Guest.ToolsVersion))" } -Evaluate {
        param($v)
        switch -Regex ("$v") {
            '^guestToolsTooOld|^guestToolsBlacklisted' { return 'Fail' }
            '^guestToolsUnmanaged' { return @{ Status = 'Review'; Note = 'Managed by the guest (open-vm-tools): check the version in the guest.' } }
            '^guestToolsNotInstalled' { return @{ Status = 'Review'; Note = 'VMware Tools is not installed or not running.' } }
            default { return 'Pass' }
        }
    } -Expected 'VMware Tools is a version that vCenter Server reports as supported.' -ValueHeader 'Tools status (version)'
}
