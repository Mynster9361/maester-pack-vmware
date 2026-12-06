function Test-CisEsxi8R7x7 {
    <#
    .SYNOPSIS
    CIS VMware ESXi 8.0 Benchmark v1.4.0 7.7: Virtual machines must limit PCI/PCIe device passthrough functionality.

    .DESCRIPTION
    This test reads the pciPassthru*.present settings of every virtual machine in scope and fails a VM where any is TRUE. Exclude a VM that needs passthrough with the CISESXI8.VmFilter setting.
    #>
    [MaesterTest(
        Id           = 'MP.CISESXI8.7.7',
        Title        = 'Virtual machines must limit PCI/PCIe device passthrough functionality',
        Severity     = 'Medium',
        Product      = 'vmware-esxi',
        Feature      = 'virtual-machines',
        Area         = 'vm-hardening',
        ResourceType = 'VirtualMachine',
        Mitre        = ('T1611', 'T1200'),
        Control      = ('cis-vmware-esxi-8:7.7'),
        Tag          = ('L1', 'Automated'),
        Service      = 'CISESXI8.vSphere',
        Permission   = ('CISESXI8.vSphere:Role:Read-only'),
        Author       = 'Mynster9361'
    )]
    [CmdletBinding()]
    [OutputType([bool])]
    param()

    Test-CisEsxi8VmCheck -GetValue { param($vm) Get-CisEsxi8VmExtraConfig -Vm $vm -Name 'pciPassthru*.present' } -MissingIsCompliant -Evaluate {
        param($v)
        if (@($v.Values | Where-Object { "$_" -match '^(?i)true$' }).Count -gt 0) { @{ Status = 'Fail'; Note = 'A PCI/PCIe passthrough device is attached.' } } else { 'Pass' }
    } -Expected 'No `pciPassthru*.present` setting is TRUE.' -ValueHeader 'pciPassthru*.present'
}
