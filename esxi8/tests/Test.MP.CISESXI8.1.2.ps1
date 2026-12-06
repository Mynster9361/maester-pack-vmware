function Test-CisEsxi8R1x2 {
    <#
    .SYNOPSIS
    CIS VMware ESXi 8.0 Benchmark v1.4.0 1.2: Host hardware must enable UEFI Secure Boot.

    .DESCRIPTION
    This recommendation cannot be fully checked through the vSphere API, so the test asks for a manual review. The UEFI Secure Boot state of the server firmware is read on the host with /usr/lib/vmware/secureboot/bin/secureBoot.py -s, which the vSphere API does not expose. The secure boot enforcement of ESXi itself is checked by recommendation 2.3.
    #>
    [MaesterTest(
        Id           = 'MP.CISESXI8.1.2',
        Title        = 'Host hardware must enable UEFI Secure Boot',
        Severity     = 'High',
        Product      = 'vmware-esxi',
        Feature      = 'hardware',
        Area         = 'hardware-management',
        ResourceType = 'Host',
        Mitre        = ('T1542.003', 'T1014'),
        Control      = ('cis-vmware-esxi-8:1.2'),
        Tag          = ('L1', 'Manual'),
        Service      = 'CISESXI8.vSphere',
        Permission   = ('CISESXI8.vSphere:Role:Read-only'),
        Author       = 'Mynster9361'
    )]
    [CmdletBinding()]
    [OutputType([bool])]
    param()

    Add-CisEsxi8ManualReview -Reason 'The UEFI Secure Boot state of the server firmware is read on the host with `/usr/lib/vmware/secureboot/bin/secureBoot.py -s`, which the vSphere API does not expose. The secure boot enforcement of ESXi itself is checked by recommendation 2.3.'
}
