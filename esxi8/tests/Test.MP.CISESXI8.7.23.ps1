function Test-CisEsxi8R7x23 {
    <#
    .SYNOPSIS
    CIS VMware ESXi 8.0 Benchmark v1.4.0 7.23: Virtual machines must restrict sharing of memory pages with other VMs.

    .DESCRIPTION
    This test reads sched.mem.pshare.salt of every virtual machine in scope and fails VMs that share a salt with another VM. Recommendation 2.10 checks that hosts restrict page sharing.
    #>
    [MaesterTest(
        Id           = 'MP.CISESXI8.7.23',
        Title        = 'Virtual machines must restrict sharing of memory pages with other VMs',
        Severity     = 'Low',
        Product      = 'vmware-esxi',
        Feature      = 'virtual-machines',
        Area         = 'vm-hardening',
        ResourceType = 'VirtualMachine',
        Mitre        = ('None'),
        Control      = ('cis-vmware-esxi-8:7.23'),
        Tag          = ('L1', 'Manual'),
        Service      = 'CISESXI8.vSphere',
        Permission   = ('CISESXI8.vSphere:Role:Read-only'),
        Author       = 'Mynster9361'
    )]
    [CmdletBinding()]
    [OutputType([bool])]
    param()

    $salts = @{}
    foreach ($vm in (Get-CisEsxi8VmView)) {
        $salt = Get-CisEsxi8VmExtraConfig -Vm $vm -Name 'sched.mem.pshare.salt'
        if ($salt) { $salts["$salt"] = 1 + [int]$salts["$salt"] }
    }
    Test-CisEsxi8VmCheck -GetValue { param($vm) Get-CisEsxi8VmExtraConfig -Vm $vm -Name 'sched.mem.pshare.salt' } -MissingIsCompliant -Evaluate {
        param($v, $vm, $c)
        if ($c.Salts["$v"] -gt 1) { @{ Status = 'Fail'; Note = 'Other VMs use the same salt, so they share memory pages.' } } else { 'Pass' }
    } -Context @{ Salts = $salts } -Expected '`sched.mem.pshare.salt` is not set, or is unique to the VM.' -ValueHeader 'sched.mem.pshare.salt'
}
