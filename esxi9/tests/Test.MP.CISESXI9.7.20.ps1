function Test-CisEsxi9R7x20 {
    <#
    .SYNOPSIS
    CIS VMware ESXi 9.0 Benchmark v1.0.0 7.20: Virtual machines must limit access through the "dvfilter" network API.

    .DESCRIPTION
    This test reads the ethernet*.filter*.name settings of every virtual machine in scope. It passes VMs without a dvFilter and asks for a review of VMs with one.
    #>
    [MaesterTest(
        Id           = 'MP.CISESXI9.7.20',
        Title        = 'Virtual machines must limit access through the "dvfilter" network API',
        Severity     = 'Medium',
        Product      = 'vmware-esxi',
        Feature      = 'virtual-machines',
        Area         = 'vm-hardening',
        ResourceType = 'VirtualMachine',
        Mitre        = ('T1040'),
        Control      = ('cis-vmware-esxi-9:7.20'),
        Tag          = ('L1', 'Manual'),
        Service      = 'CISESXI9.vSphere',
        Permission   = ('CISESXI9.vSphere:Role:Read-only'),
        Author       = 'Mynster9361'
    )]
    [CmdletBinding()]
    [OutputType([bool])]
    param()

    Test-CisEsxi9VmCheck -GetValue { param($vm) Get-CisEsxi9VmExtraConfig -Vm $vm -Name 'ethernet*.filter*.name' } -MissingIsCompliant -Evaluate {
        param($v)
        @{ Status = 'Review'; Note = 'A dvFilter is configured: check that it belongs to an approved security appliance.' }
    } -Expected 'No `ethernet*.filter*.name` setting is set, unless it names an approved dvFilter.' -ValueHeader 'dvFilter'
}
