function Test-CisEsxi9R5x11 {
    <#
    .SYNOPSIS
    CIS VMware ESXi 9.0 Benchmark v1.0.0 5.11: Host must isolate management communications.

    .DESCRIPTION
    This recommendation cannot be fully checked through the vSphere API, so the test asks for a manual review. Check that management traffic uses only dedicated VMkernel interfaces on an isolated network. The VMkernel interfaces of each host and the traffic they carry are listed below.
    #>
    [MaesterTest(
        Id           = 'MP.CISESXI9.5.11',
        Title        = 'Host must isolate management communications',
        Severity     = 'High',
        Product      = 'vmware-esxi',
        Feature      = 'network',
        Area         = 'network-security',
        ResourceType = 'Host',
        Mitre        = ('T1599', 'T1040', 'T1210'),
        Control      = ('cis-vmware-esxi-9:5.11'),
        Tag          = ('L1', 'Manual'),
        Service      = 'CISESXI9.vSphere',
        Permission   = ('CISESXI9.vSphere:Role:Read-only'),
        Author       = 'Mynster9361'
    )]
    [CmdletBinding()]
    [OutputType([bool])]
    param()

    $rows = foreach ($h in (Get-CisEsxi9VMHost)) {
        $vmk = @(Get-VMHostNetworkAdapter -VMHost $h -VMKernel -ErrorAction Stop | ForEach-Object {
                $traffic = @(
                    $(if ($_.ManagementTrafficEnabled) { 'Management' }), $(if ($_.VMotionEnabled) { 'vMotion' }),
                    $(if ($_.VsanTrafficEnabled) { 'vSAN' }), $(if ($_.FaultToleranceLoggingEnabled) { 'FT' })
                ) | Where-Object { $_ }
                "$($_.Name) $($_.IP) [$($traffic -join '/')]"
            })
        New-CisEsxi9Row -Name $h.Name -Value ($vmk -join '; ') -Status Review
    }
    Add-CisEsxi9ManualReview -Reason 'Check that management traffic uses only dedicated VMkernel interfaces on an isolated network. The VMkernel interfaces of each host and the traffic they carry are listed below.' -Rows @($rows)
}
