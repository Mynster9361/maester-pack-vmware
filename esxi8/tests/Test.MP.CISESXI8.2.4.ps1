function Test-CisEsxi8R2x4 {
    <#
    .SYNOPSIS
    CIS VMware ESXi 8.0 Benchmark v1.4.0 2.4: Host image profile acceptance level must be PartnerSupported or higher.

    .DESCRIPTION
    This test reads esxcli software acceptance get on every ESXi host in scope and passes when the acceptance level is VMwareCertified, VMwareAccepted or PartnerSupported.
    #>
    [MaesterTest(
        Id           = 'MP.CISESXI8.2.4',
        Title        = 'Host image profile acceptance level must be PartnerSupported or higher',
        Severity     = 'Critical',
        Product      = 'vmware-esxi',
        Feature      = 'base',
        Area         = 'platform-security',
        ResourceType = 'Host',
        Mitre        = ('T1553.006', 'T1554', 'T1014'),
        Control      = ('cis-vmware-esxi-8:2.4'),
        Tag          = ('L1', 'Automated', 'Extended'),
        Service      = 'CISESXI8.vSphere',
        Permission   = ('CISESXI8.vSphere:Privilege:Global.Settings'),
        Author       = 'Mynster9361'
    )]
    [CmdletBinding()]
    [OutputType([bool])]
    param()

    Test-CisEsxi8HostEsxCli -Command 'software.acceptance.get' -Operator in -ExpectedValue @('VMwareCertified', 'VMwareAccepted', 'PartnerSupported') -Expected 'The image profile acceptance level is VMwareCertified, VMwareAccepted or PartnerSupported.'
}
