function Test-CisEsxi9R2x1 {
    <#
    .SYNOPSIS
    CIS VMware ESXi 9.0 Benchmark v1.0.0 2.1: Host must run software that has not reached End of General Support status.

    .DESCRIPTION
    This recommendation cannot be fully checked through the vSphere API, so the test asks for a manual review. Compare the version and build of each host, listed below, with the Broadcom product lifecycle matrix.
    #>
    [MaesterTest(
        Id           = 'MP.CISESXI9.2.1',
        Title        = 'Host must run software that has not reached End of General Support status',
        Severity     = 'Critical',
        Product      = 'vmware-esxi',
        Feature      = 'base',
        Area         = 'configuration',
        ResourceType = 'Host',
        Mitre        = ('T1190', 'T1210', 'T1068'),
        Control      = ('cis-vmware-esxi-9:2.1'),
        Tag          = ('L1', 'Manual'),
        Service      = 'CISESXI9.vSphere',
        Permission   = ('CISESXI9.vSphere:Role:Read-only'),
        Author       = 'Mynster9361'
    )]
    [CmdletBinding()]
    [OutputType([bool])]
    param()

    $rows = foreach ($h in (Get-CisEsxi9VMHost)) {
        New-CisEsxi9Row -Name $h.Name -Value "ESXi $($h.Version) build $($h.Build)" -Status Review
    }
    Add-CisEsxi9ManualReview -Reason 'Compare the version and build of each host, listed below, with the Broadcom product lifecycle matrix.' -Rows @($rows)
}
