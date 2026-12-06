function Test-CisEsxi8R8x2 {
    <#
    .SYNOPSIS
    CIS VMware ESXi 8.0 Benchmark v1.4.0 8.2: VMware Tools must have all software updates installed.

    .DESCRIPTION
    This test reads the VMware Tools version status that vCenter Server reports for every virtual machine in scope and passes when it is current. Guests that manage their own tools (open-vm-tools) or have none running need a review.
    #>
    [MaesterTest(
        Id           = 'MP.CISESXI8.8.2',
        Title        = 'VMware Tools must have all software updates installed',
        Severity     = 'High',
        Product      = 'vmware-esxi',
        Feature      = 'vmware-tools',
        Area         = 'patching',
        ResourceType = 'VirtualMachine',
        Mitre        = ('T1210', 'T1068', 'T1611'),
        Control      = ('cis-vmware-esxi-8:8.2'),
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
            '^guestToolsCurrent|^guestToolsSupportedNew|^guestToolsTooNew' { return 'Pass' }
            '^guestToolsUnmanaged' { return @{ Status = 'Review'; Note = 'Managed by the guest (open-vm-tools): check that the guest package is up to date.' } }
            '^guestToolsNotInstalled' { return @{ Status = 'Review'; Note = 'VMware Tools is not installed or not running.' } }
            default { return 'Fail' }
        }
    } -Expected 'VMware Tools is current.' -ValueHeader 'Tools status (version)'
}
