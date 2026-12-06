function Test-CisEsxi9R2x4 {
    <#
    .SYNOPSIS
    CIS VMware ESXi 9.0 Benchmark v1.0.0 2.4: Host image profile acceptance level must be PartnerSupported or higher.

    .DESCRIPTION
    This test reads esxcli software acceptance get on every ESXi host in scope and passes when the acceptance level is VMwareCertified, VMwareAccepted or PartnerSupported.
    #>
    [MaesterTest(
        Id           = 'MP.CISESXI9.2.4',
        Title        = 'Host image profile acceptance level must be PartnerSupported or higher',
        Severity     = 'Critical',
        Product      = 'vmware-esxi',
        Feature      = 'base',
        Area         = 'platform-security',
        ResourceType = 'Host',
        Mitre        = ('T1553.006', 'T1554', 'T1014'),
        Control      = ('cis-vmware-esxi-9:2.4'),
        Tag          = ('L1', 'Automated', 'Extended'),
        Service      = 'CISESXI9.vSphere',
        Permission   = ('CISESXI9.vSphere:Privilege:Global.Settings'),
        Author       = 'Mynster9361'
    )]
    [CmdletBinding()]
    [OutputType([bool])]
    param()

    Test-CisEsxi9HostEsxCli -Command 'software.acceptance.get' -Operator in -ExpectedValue @('VMwareCertified', 'VMwareAccepted', 'PartnerSupported') -Expected 'The image profile acceptance level is VMwareCertified, VMwareAccepted or PartnerSupported.'
}
