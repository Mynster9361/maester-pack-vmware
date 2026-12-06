function Test-CisEsxi9R1x1 {
    <#
    .SYNOPSIS
    CIS VMware ESXi 9.0 Benchmark v1.0.0 1.1: Host hardware must have auditable, authentic, and up to date system & device firmware.

    .DESCRIPTION
    This recommendation cannot be fully checked through the vSphere API, so the test asks for a manual review. Firmware versions of the BIOS/UEFI, BMC, NICs, HBAs and other devices are not reported by the vSphere API. The hardware model and BIOS version of each host are listed below.
    #>
    [MaesterTest(
        Id           = 'MP.CISESXI9.1.1',
        Title        = 'Host hardware must have auditable, authentic, and up to date system & device firmware',
        Severity     = 'High',
        Product      = 'vmware-esxi',
        Feature      = 'hardware',
        Area         = 'hardware-management',
        ResourceType = 'Host',
        Mitre        = ('T1542.001', 'T1495'),
        Control      = ('cis-vmware-esxi-9:1.1'),
        Tag          = ('L1', 'Manual'),
        Service      = 'CISESXI9.vSphere',
        Permission   = ('CISESXI9.vSphere:Role:Read-only'),
        Author       = 'Mynster9361'
    )]
    [CmdletBinding()]
    [OutputType([bool])]
    param()

    $rows = foreach ($h in (Get-CisEsxi9VMHost)) {
        $bios = $h.ExtensionData.Hardware.BiosInfo
        New-CisEsxi9Row -Name $h.Name -Value "$($h.Manufacturer) $($h.Model); BIOS $($bios.BiosVersion) ($(if ($bios.ReleaseDate) { $bios.ReleaseDate.ToString('yyyy-MM-dd') }))" -Status Review
    }
    Add-CisEsxi9ManualReview -Reason 'Firmware versions of the BIOS/UEFI, BMC, NICs, HBAs and other devices are not reported by the vSphere API. The hardware model and BIOS version of each host are listed below.' -Rows @($rows)
}
