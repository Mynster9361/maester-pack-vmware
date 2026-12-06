function Test-CisEsxi9R5x5 {
    <#
    .SYNOPSIS
    CIS VMware ESXi 9.0 Benchmark v1.0.0 5.5: Host should deactivate virtual hardware management network interfaces.

    .DESCRIPTION
    This recommendation cannot be fully checked through the vSphere API, so the test asks for a manual review. Check that no VMkernel interface or NIC is used for hardware management (for example the vusb0 Redfish host interface), unless it is required. The VMkernel interfaces of each host are listed below.
    #>
    [MaesterTest(
        Id           = 'MP.CISESXI9.5.5',
        Title        = 'Host should deactivate virtual hardware management network interfaces',
        Severity     = 'Medium',
        Product      = 'vmware-esxi',
        Feature      = 'network',
        Area         = 'network-security',
        ResourceType = 'Host',
        Mitre        = ('T1599', 'T1133'),
        Control      = ('cis-vmware-esxi-9:5.5'),
        Tag          = ('L2', 'Manual'),
        Service      = 'CISESXI9.vSphere',
        Permission   = ('CISESXI9.vSphere:Role:Read-only'),
        Author       = 'Mynster9361'
    )]
    [CmdletBinding()]
    [OutputType([bool])]
    param()

    $rows = foreach ($h in (Get-CisEsxi9VMHost)) {
        $nics = @(Get-VMHostNetworkAdapter -VMHost $h -ErrorAction Stop | ForEach-Object { if ($_.PortGroupName) { "$($_.Name) ($($_.PortGroupName))" } else { $_.Name } })
        New-CisEsxi9Row -Name $h.Name -Value ($nics -join ', ') -Status Review
    }
    Add-CisEsxi9ManualReview -Reason 'Check that no VMkernel interface or NIC is used for hardware management (for example the vusb0 Redfish host interface), unless it is required. The VMkernel interfaces of each host are listed below.' -Rows @($rows)
}
