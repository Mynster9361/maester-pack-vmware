function Test-CisEsxi9R7x2 {
    <#
    .SYNOPSIS
    CIS VMware ESXi 9.0 Benchmark v1.0.0 7.2: Virtual machines must require encryption for vMotion.

    .DESCRIPTION
    This test reads the encrypted vMotion setting of every virtual machine in scope and passes when it is Required (the default is Opportunistic).
    #>
    [MaesterTest(
        Id           = 'MP.CISESXI9.7.2',
        Title        = 'Virtual machines must require encryption for vMotion',
        Severity     = 'Medium',
        Product      = 'vmware-esxi',
        Feature      = 'virtual-machines',
        Area         = 'vm-hardening',
        ResourceType = 'VirtualMachine',
        Mitre        = ('T1040', 'T1557'),
        Control      = ('cis-vmware-esxi-9:7.2'),
        Tag          = ('L1', 'Manual'),
        Service      = 'CISESXI9.vSphere',
        Permission   = ('CISESXI9.vSphere:Role:Read-only'),
        Author       = 'Mynster9361'
    )]
    [CmdletBinding()]
    [OutputType([bool])]
    param()

    Test-CisEsxi9VmCheck -GetValue { param($vm) [string]$vm.Config.MigrateEncryption } -Operator eq -ExpectedValue 'required' -Expected 'Encrypted vMotion is Required.' -ValueHeader 'Encrypted vMotion'
}
