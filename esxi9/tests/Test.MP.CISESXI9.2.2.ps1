function Test-CisEsxi9R2x2 {
    <#
    .SYNOPSIS
    CIS VMware ESXi 9.0 Benchmark v1.0.0 2.2: Host must have all software updates installed.

    .DESCRIPTION
    With the CISESXI9.MinimumBuild setting, this test passes hosts whose build is that build or later. Without it, the test lists the version and build of each host for a manual review.
    #>
    [MaesterTest(
        Id           = 'MP.CISESXI9.2.2',
        Title        = 'Host must have all software updates installed',
        Severity     = 'Critical',
        Product      = 'vmware-esxi',
        Feature      = 'base',
        Area         = 'patching',
        ResourceType = 'Host',
        Mitre        = ('T1190', 'T1210', 'T1068'),
        Control      = ('cis-vmware-esxi-9:2.2'),
        Tag          = ('L1', 'Manual'),
        Service      = 'CISESXI9.vSphere',
        Permission   = ('CISESXI9.vSphere:Role:Read-only'),
        Author       = 'Mynster9361'
    )]
    [CmdletBinding()]
    [OutputType([bool])]
    param(
        # The lowest ESXi build number that has all approved patches. 0: list the builds for a manual review.
        [MaesterParameter(Setting = 'CISESXI9.MinimumBuild')]
        [int] $MinimumBuild = 0
    )

    if ($MinimumBuild -le 0) {
        $rows = foreach ($h in (Get-CisEsxi9VMHost)) {
            New-CisEsxi9Row -Name $h.Name -Value "ESXi $($h.Version) build $($h.Build)" -Status Review
        }
        return Add-CisEsxi9ManualReview -Reason 'Set the `CISESXI9.MinimumBuild` setting to the build of your current patch baseline to check it automatically. The version and build of each host are listed below.' -Rows @($rows)
    }
    Test-CisEsxi9HostCheck -GetValue { param($h) [int]$h.Build } -Operator ge -ExpectedValue $MinimumBuild -Expected "The ESXi build is $MinimumBuild or later." -ValueHeader 'Build'
}
