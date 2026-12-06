function Test-CisEsxi8R8x3 {
    <#
    .SYNOPSIS
    CIS VMware ESXi 8.0 Benchmark v1.4.0 8.3: VMware Tools should configure automatic upgrades as appropriate for the environment.

    .DESCRIPTION
    This test reads the VMware Tools upgrade policy of every virtual machine in scope. With the UpgradePolicy test parameter it passes VMs that use that policy; without it, it lists the policies for a review.
    #>
    [MaesterTest(
        Id           = 'MP.CISESXI8.8.3',
        Title        = 'VMware Tools should configure automatic upgrades as appropriate for the environment',
        Severity     = 'Low',
        Product      = 'vmware-esxi',
        Feature      = 'vmware-tools',
        Area         = 'patching',
        ResourceType = 'VirtualMachine',
        Mitre        = ('T1210', 'T1068'),
        Control      = ('cis-vmware-esxi-8:8.3'),
        Tag          = ('L1', 'Manual'),
        Service      = 'CISESXI8.vSphere',
        Permission   = ('CISESXI8.vSphere:Role:Read-only'),
        Author       = 'Mynster9361'
    )]
    [CmdletBinding()]
    [OutputType([bool])]
    param(
        # The approved VMware Tools upgrade policy: manual or upgradeAtPowerCycle. Empty: list the policies for a review.
        [string] $UpgradePolicy = ''
    )

    Test-CisEsxi8VmCheck -GetValue { param($vm) [string]$vm.Config.Tools.ToolsUpgradePolicy } -Evaluate {
        param($v, $vm, $c)
        if (-not $c.Policy) { return 'Review' }
        if ("$v" -eq $c.Policy) { 'Pass' } else { 'Fail' }
    } -Context @{ Policy = $UpgradePolicy } -Expected $(if ($UpgradePolicy) { "The VMware Tools upgrade policy is $UpgradePolicy." } else { 'The VMware Tools upgrade policy matches your change management. Set `UpgradePolicy` in `TestSettings` to check it.' }) -ValueHeader 'Upgrade policy'
}
