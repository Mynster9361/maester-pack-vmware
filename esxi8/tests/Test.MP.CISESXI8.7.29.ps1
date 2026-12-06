function Test-CisEsxi8R7x29 {
    <#
    .SYNOPSIS
    CIS VMware ESXi 8.0 Benchmark v1.4.0 7.29: Virtual machines should have virtual machine hardware version 19 or newer.

    .DESCRIPTION
    This test reads the virtual hardware version of every virtual machine in scope and passes when it is vmx-19 or later.
    #>
    [MaesterTest(
        Id           = 'MP.CISESXI8.7.29',
        Title        = 'Virtual machines should have virtual machine hardware version 19 or newer',
        Severity     = 'Low',
        Product      = 'vmware-esxi',
        Feature      = 'virtual-machines',
        Area         = 'vm-hardening',
        ResourceType = 'VirtualMachine',
        Mitre        = ('T1611'),
        Control      = ('cis-vmware-esxi-8:7.29'),
        Tag          = ('L2', 'Manual'),
        Service      = 'CISESXI8.vSphere',
        Permission   = ('CISESXI8.vSphere:Role:Read-only'),
        Author       = 'Mynster9361'
    )]
    [CmdletBinding()]
    [OutputType([bool])]
    param(
        # The lowest accepted virtual hardware version.
        [int] $MinimumVersion = 19
    )

    Test-CisEsxi8VmCheck -GetValue { param($vm) [string]$vm.Config.Version } -Evaluate {
        param($v, $vm, $c)
        if ("$v" -match '^vmx-(\d+)$' -and [int]$Matches[1] -ge $c.Minimum) { 'Pass' } else { 'Fail' }
    } -Context @{ Minimum = $MinimumVersion } -Expected "The virtual hardware version is vmx-$MinimumVersion or later." -ValueHeader 'Hardware version'
}
