function Test-CisEsxi9R7x3 {
    <#
    .SYNOPSIS
    CIS VMware ESXi 9.0 Benchmark v1.0.0 7.3: Virtual machines must require encryption for Fault Tolerance.

    .DESCRIPTION
    This test reads the Fault Tolerance encryption mode of every virtual machine in scope and passes when it is Required (the default is Opportunistic).
    #>
    [MaesterTest(
        Id           = 'MP.CISESXI9.7.3',
        Title        = 'Virtual machines must require encryption for Fault Tolerance',
        Severity     = 'Medium',
        Product      = 'vmware-esxi',
        Feature      = 'virtual-machines',
        Area         = 'vm-hardening',
        ResourceType = 'VirtualMachine',
        Mitre        = ('T1040', 'T1557'),
        Control      = ('cis-vmware-esxi-9:7.3'),
        Tag          = ('L1', 'Manual'),
        Service      = 'CISESXI9.vSphere',
        Permission   = ('CISESXI9.vSphere:Role:Read-only'),
        Author       = 'Mynster9361'
    )]
    [CmdletBinding()]
    [OutputType([bool])]
    param()

    Test-CisEsxi9VmCheck -GetValue { param($vm) [string]$vm.Config.FtEncryptionMode } -Operator eq -ExpectedValue 'ftEncryptionRequired' -Expected 'Encrypted Fault Tolerance is Required.' -ValueHeader 'Encrypted FT'
}
