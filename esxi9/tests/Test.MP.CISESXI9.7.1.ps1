function Test-CisEsxi9R7x1 {
    <#
    .SYNOPSIS
    CIS VMware ESXi 9.0 Benchmark v1.0.0 7.1: Virtual machines must enable Secure Boot.

    .DESCRIPTION
    This test reads the firmware and boot options of every virtual machine in scope and passes when Secure Boot is enabled.
    #>
    [MaesterTest(
        Id           = 'MP.CISESXI9.7.1',
        Title        = 'Virtual machines must enable Secure Boot',
        Severity     = 'Medium',
        Product      = 'vmware-esxi',
        Feature      = 'virtual-machines',
        Area         = 'vm-hardening',
        ResourceType = 'VirtualMachine',
        Mitre        = ('T1542.003', 'T1014'),
        Control      = ('cis-vmware-esxi-9:7.1'),
        Tag          = ('L2', 'Manual'),
        Service      = 'CISESXI9.vSphere',
        Permission   = ('CISESXI9.vSphere:Role:Read-only'),
        Author       = 'Mynster9361'
    )]
    [CmdletBinding()]
    [OutputType([bool])]
    param()

    Test-CisEsxi9VmCheck -GetValue {
        param($vm)
        "Firmware: $($vm.Config.Firmware); Secure Boot: $([bool]$vm.Config.BootOptions.EfiSecureBootEnabled)"
    } -Evaluate {
        param($v)
        if ("$v" -match 'Secure Boot: True') { 'Pass' }
        elseif ("$v" -match 'Firmware: bios') { @{ Status = 'Fail'; Note = 'BIOS firmware: switch to EFI to use Secure Boot.' } }
        else { 'Fail' }
    } -Expected 'The VM uses EFI firmware with Secure Boot enabled.' -ValueHeader 'Boot'
}
