function Get-CisEsxi9Server {
    <#
    .SYNOPSIS
    Returns the vCenter Server or ESXi connections the pack reads from.

    .DESCRIPTION
    The server the connector connected to, else every connected server in $global:DefaultVIServers (a session
    opened with Connect-VIServer before Maester ran).
    #>
    [Diagnostics.CodeAnalysis.SuppressMessageAttribute('PSAvoidGlobalVars', '', Justification = 'PowerCLI keeps its connections in $global:DefaultVIServers.')]
    [CmdletBinding()]
    [OutputType([object[]])]
    param()

    $state = Get-MtConnectionState
    if ($state -and $state.ViServer -and $state.ViServer.IsConnected) { return @($state.ViServer) }
    @($global:DefaultVIServers | Where-Object { $_.IsConnected })
}

function Get-CisEsxi9Cache {
    <#
    .SYNOPSIS
    Returns the data cache that the pack's tests share during a run.

    .DESCRIPTION
    Inventory, advanced settings and esxcli output are read once and reused by every test. The cache is
    emptied when the connected servers change or after 30 minutes, so a later run in the same session reads
    current data.
    #>
    [CmdletBinding()]
    [OutputType([hashtable])]
    param()

    $key = (@(Get-CisEsxi9Server) | ForEach-Object { "$($_.Name)|$($_.SessionId)" }) -join ';'
    if (-not $script:CisEsxi9Cache -or $script:CisEsxi9Cache.Key -ne $key -or $script:CisEsxi9Cache.Created -lt (Get-Date).AddMinutes(-30)) {
        $script:CisEsxi9Cache = @{ Key = $key; Created = Get-Date; Data = @{} }
    }
    $script:CisEsxi9Cache.Data
}

function Test-CisEsxi9NameInScope {
    <#
    .SYNOPSIS
    True when a name matches one of the wildcard patterns of a filter setting.
    #>
    [CmdletBinding()]
    [OutputType([bool])]
    param(
        [Parameter(Mandatory)] [string] $Name,
        [Parameter()] [string[]] $Pattern
    )

    $patterns = @($Pattern | Where-Object { $_ })
    if ($patterns.Count -eq 0) { return $true }
    foreach ($p in $patterns) { if ($Name -like $p) { return $true } }
    $false
}

function Get-CisEsxi9VMHost {
    <#
    .SYNOPSIS
    Returns the ESXi hosts in scope: connected or in maintenance mode, filtered by CISESXI9.HostFilter.
    #>
    [CmdletBinding()]
    [OutputType([object[]])]
    param()

    $cache = Get-CisEsxi9Cache
    if (-not $cache.ContainsKey('VMHost')) {
        $filter = @(Get-MtSetting -Name 'CISESXI9.HostFilter' -Default @('*'))
        $cache.VMHost = @(Get-VMHost -Server (Get-CisEsxi9Server) -ErrorAction Stop |
                Where-Object { $_.ConnectionState -in 'Connected', 'Maintenance' -and (Test-CisEsxi9NameInScope -Name $_.Name -Pattern $filter) } |
                Sort-Object Name)
    }
    $cache.VMHost
}

function Get-CisEsxi9VmView {
    <#
    .SYNOPSIS
    Returns the virtual machines in scope as vSphere API views, filtered by CISESXI9.VmFilter. Templates are left out.
    #>
    [CmdletBinding()]
    [OutputType([object[]])]
    param()

    $cache = Get-CisEsxi9Cache
    if (-not $cache.ContainsKey('VmView')) {
        $filter = @(Get-MtSetting -Name 'CISESXI9.VmFilter' -Default @('*'))
        $properties = @(
            'Name', 'Config.Template', 'Config.ExtraConfig', 'Config.Hardware.Device', 'Config.Firmware', 'Config.BootOptions',
            'Config.MigrateEncryption', 'Config.FtEncryptionMode', 'Config.Version', 'Config.Tools', 'Guest.ToolsVersionStatus2',
            'Guest.ToolsVersion', 'Runtime.PowerState'
        )
        $cache.VmView = @(Get-View -Server (Get-CisEsxi9Server) -ViewType VirtualMachine -Property $properties -ErrorAction Stop |
                Where-Object { -not $_.Config.Template -and (Test-CisEsxi9NameInScope -Name $_.Name -Pattern $filter) } |
                Sort-Object Name)
    }
    $cache.VmView
}

function Get-CisEsxi9HostAdvancedSetting {
    <#
    .SYNOPSIS
    Returns the value of an advanced setting on a host, or $null when the host does not have it.
    All of a host's advanced settings are read once and cached.
    #>
    [CmdletBinding()]
    [OutputType([object])]
    param(
        [Parameter(Mandatory)] [object] $VMHost,
        [Parameter(Mandatory)] [string] $Name
    )

    $cache = Get-CisEsxi9Cache
    $key = "AdvancedSetting|$($VMHost.Id)"
    if (-not $cache.ContainsKey($key)) {
        $settings = @{}
        foreach ($s in (Get-AdvancedSetting -Entity $VMHost -ErrorAction Stop)) { $settings[$s.Name] = $s.Value }
        $cache[$key] = $settings
    }
    $settings = $cache[$key]
    $match = @($settings.Keys | Where-Object { $_ -eq $Name })
    if ($match.Count -eq 0) { return $null }
    $settings[$match[0]]
}

function Get-CisEsxi9HostService {
    <#
    .SYNOPSIS
    Returns a host service (Key, Label, Policy, Running), or $null when the host does not have it.
    #>
    [CmdletBinding()]
    [OutputType([object])]
    param(
        [Parameter(Mandatory)] [object] $VMHost,
        [Parameter(Mandatory)] [string] $Key
    )

    $cache = Get-CisEsxi9Cache
    $cacheKey = "Service|$($VMHost.Id)"
    if (-not $cache.ContainsKey($cacheKey)) { $cache[$cacheKey] = @(Get-VMHostService -VMHost $VMHost -ErrorAction Stop) }
    $cache[$cacheKey] | Where-Object { $_.Key -eq $Key } | Select-Object -First 1
}

function Invoke-CisEsxi9EsxCli {
    <#
    .SYNOPSIS
    Runs a read-only esxcli command on a host through Get-EsxCli -V2 and caches its output.

    .EXAMPLE
    Invoke-CisEsxi9EsxCli -VMHost $h -Command 'system.ssh.server.config.list'

    .EXAMPLE
    Invoke-CisEsxi9EsxCli -VMHost $h -Command 'system.settings.kernel.list' -Arguments @{ option = 'execInstalledOnly' }
    #>
    [CmdletBinding()]
    [OutputType([object])]
    param(
        [Parameter(Mandatory)] [object] $VMHost,
        [Parameter(Mandatory)] [string] $Command,
        [Parameter()] [hashtable] $Arguments
    )

    $cache = Get-CisEsxi9Cache
    $esxKey = "EsxCli|$($VMHost.Id)"
    if (-not $cache.ContainsKey($esxKey)) { $cache[$esxKey] = Get-EsxCli -VMHost $VMHost -V2 -ErrorAction Stop }
    $argText = if ($Arguments) { ($Arguments.Keys | Sort-Object | ForEach-Object { "$_=$($Arguments[$_])" }) -join ',' } else { '' }
    $key = "EsxCliResult|$($VMHost.Id)|$Command|$argText"
    if (-not $cache.ContainsKey($key)) {
        $node = $cache[$esxKey]
        foreach ($part in $Command.Split('.')) {
            $node = $node.$part
            if ($null -eq $node) { throw "esxcli $($Command.Replace('.', ' ')) is not available on $($VMHost.Name) (ESXi $($VMHost.Version))." }
        }
        try {
            $cache[$key] = if ($Arguments) { $node.Invoke($Arguments) } else { $node.Invoke() }
        } catch {
            # ESXi answers a missing privilege with 'Permission ... denied' or an HTTP 500. Name what to grant.
            $need = @{ 'software.acceptance.get' = 'Global.Settings'; 'system.ssh.server.config.list' = 'Global.Settings'; 'system.account.list' = 'the Administrator role' }[$Command]
            if ($need -and "$($_.Exception.GetBaseException().Message)" -match '(?i)permission|denied|500') {
                throw "esxcli $($Command.Replace('.', ' ')) was refused: the account needs $need on the host (see Permissions in the pack README)."
            }
            throw
        }
    }
    $cache[$key]
}

function Get-CisEsxi9EsxCliValue {
    <#
    .SYNOPSIS
    Returns one value from esxcli output: a property of the result, or the Value of a Key/Value row (such as
    the rows of system ssh server config list).
    #>
    [CmdletBinding()]
    [OutputType([object])]
    param(
        [Parameter(Mandatory)] [object] $VMHost,
        [Parameter(Mandatory)] [string] $Command,
        [Parameter()] [hashtable] $Arguments,
        # The property to read from the result.
        [Parameter()] [string] $Property,
        # For Key/Value output: the key to find. Its Value is returned.
        [Parameter()] [string] $Key
    )

    $result = Invoke-CisEsxi9EsxCli -VMHost $VMHost -Command $Command -Arguments $Arguments
    if ($Key) {
        $row = @($result) | Where-Object { $_.Key -eq $Key } | Select-Object -First 1
        if ($row) { return $row.Value }
        return $null
    }
    if ($Property) {
        $row = @($result) | Select-Object -First 1
        if ($row -and $row.PSObject.Properties[$Property]) { return $row.$Property }
        return $null
    }
    $result
}

function Get-CisEsxi9VmExtraConfig {
    <#
    .SYNOPSIS
    Returns the value of a VM advanced setting (ExtraConfig key), or $null when it is not set.
    A key with wildcards returns a hashtable of every matching key.
    #>
    [CmdletBinding()]
    [OutputType([object])]
    param(
        [Parameter(Mandatory)] [object] $Vm,
        [Parameter(Mandatory)] [string] $Name
    )

    $options = @($Vm.Config.ExtraConfig)
    if ([System.Management.Automation.WildcardPattern]::ContainsWildcardCharacters($Name)) {
        $found = @{}
        foreach ($o in ($options | Where-Object { $_.Key -like $Name })) { $found[$o.Key] = $o.Value }
        return $found
    }
    $match = $options | Where-Object { $_.Key -eq $Name } | Select-Object -First 1
    if ($match) { return $match.Value }
    $null
}

function ConvertTo-CisEsxi9Comparable {
    <#
    .SYNOPSIS
    Normalises a setting value for comparison: booleans and 'true'/'false' strings to lower-case text,
    numbers and numeric strings to double, other text trimmed.
    #>
    [CmdletBinding()]
    [OutputType([object])]
    param([Parameter()] [AllowNull()] [object] $Value)

    if ($null -eq $Value) { return $null }
    if ($Value -is [bool]) { return $Value.ToString().ToLowerInvariant() }
    if ($Value -is [int] -or $Value -is [long] -or $Value -is [double] -or $Value -is [decimal]) { return [double]$Value }
    $text = ([string]$Value).Trim()
    if ($text -match '^(?i)(true|false)$') { return $text.ToLowerInvariant() }
    $number = 0.0
    if ([double]::TryParse($text, [System.Globalization.NumberStyles]::Float, [System.Globalization.CultureInfo]::InvariantCulture, [ref]$number)) { return $number }
    $text
}

function Test-CisEsxi9Value {
    <#
    .SYNOPSIS
    Compares a value with what a recommendation expects.

    .DESCRIPTION
    Operators:
    - eq, ne: equal, not equal (case-insensitive; booleans and numbers are compared as such)
    - le, ge: at most, at least
    - range: between Expected[0] and Expected[1], inclusive
    - in, notin: one of / none of the values in Expected
    - empty, notempty: no value / any value
    - match: matches the regular expression in Expected
    #>
    [CmdletBinding()]
    [OutputType([bool])]
    param(
        [Parameter()] [AllowNull()] [object] $Value,
        [Parameter(Mandatory)] [ValidateSet('eq', 'ne', 'le', 'ge', 'range', 'in', 'notin', 'empty', 'notempty', 'match')] [string] $Operator,
        [Parameter()] [AllowNull()] [object] $Expected
    )

    $v = ConvertTo-CisEsxi9Comparable $Value
    switch ($Operator) {
        'empty' { return ($null -eq $v -or "$v" -eq '') }
        'notempty' { return -not ($null -eq $v -or "$v" -eq '') }
        'eq' { return ($null -ne $v -and $v -eq (ConvertTo-CisEsxi9Comparable $Expected)) }
        'ne' { return ($null -eq $v -or $v -ne (ConvertTo-CisEsxi9Comparable $Expected)) }
        'le' { return ($v -is [double] -and $v -le [double]$Expected) }
        'ge' { return ($v -is [double] -and $v -ge [double]$Expected) }
        'range' { return ($v -is [double] -and $v -ge [double]$Expected[0] -and $v -le [double]$Expected[1]) }
        'in' { return ($null -ne $v -and @($Expected | ForEach-Object { ConvertTo-CisEsxi9Comparable $_ }) -contains $v) }
        'notin' { return ($null -eq $v -or @($Expected | ForEach-Object { ConvertTo-CisEsxi9Comparable $_ }) -notcontains $v) }
        'match' { return ($null -ne $v -and "$v" -match [string]$Expected) }
    }
    $false
}

function ConvertTo-CisEsxi9MarkdownText {
    <#
    .SYNOPSIS
    Makes a value safe for a Markdown table cell.
    #>
    [CmdletBinding()]
    [OutputType([string])]
    param([Parameter()] [AllowNull()] [object] $Value)

    if ($null -eq $Value) { return '*(not set)*' }
    if ($Value -is [System.Collections.IDictionary] -and $Value.Count -eq 0) { return '*(not set)*' }
    if ($Value -is [System.Collections.IDictionary]) { $Value = ($Value.Keys | Sort-Object | ForEach-Object { "$_=$($Value[$_])" }) -join ', ' }
    elseif ($Value -is [array]) { $Value = ($Value | ForEach-Object { "$_" }) -join ', ' }
    $text = [string]$Value
    if ($text -eq '') { return '*(empty)*' }
    $text = $text -replace '\r?\n', ' ' -replace '\|', '\|'
    if ($text.Length -gt 200) { $text = $text.Substring(0, 197) + '...' }
    $text
}

function New-CisEsxi9Row {
    <#
    .SYNOPSIS
    Creates one result row: the object checked, the value found and its status (Pass, Fail or Review).
    #>
    [Diagnostics.CodeAnalysis.SuppressMessageAttribute('PSUseShouldProcessForStateChangingFunctions', '', Justification = 'Creates an object in memory only.')]
    [CmdletBinding()]
    [OutputType([pscustomobject])]
    param(
        [Parameter(Mandatory)] [string] $Name,
        [Parameter()] [AllowNull()] [object] $Value,
        [Parameter(Mandatory)] [ValidateSet('Pass', 'Fail', 'Review')] [string] $Status,
        [Parameter()] [string] $Note
    )

    [pscustomobject]@{ Name = $Name; Value = $Value; Status = $Status; Note = $Note }
}

function Complete-CisEsxi9Check {
    <#
    .SYNOPSIS
    Reports the rows of a check as the test result and returns the outcome.

    .DESCRIPTION
    - Any Fail row: the test fails.
    - Otherwise any Review row: the test is marked Investigate.
    - Otherwise: the test passes.
    - No rows: the test is skipped because nothing is in scope.
    Rows that need attention are listed first. In large environments, compliant rows are counted rather than listed.
    #>
    [CmdletBinding()]
    [OutputType([bool])]
    param(
        [Parameter()] [AllowEmptyCollection()] [object[]] $Rows = @(),
        # What the rows are: host, virtual machine, port group, ...
        [Parameter()] [string] $ObjectType = 'host',
        # The plural of ObjectType, when adding an s is wrong.
        [Parameter()] [string] $ObjectTypePlural,
        # What a compliant value is, in words.
        [Parameter()] [string] $Expected,
        # A heading for the Value column.
        [Parameter()] [string] $ValueHeader = 'Value',
        # Text shown above the table.
        [Parameter()] [string] $Note,
        # Text shown when no objects are in scope. Skips the test when not set.
        [Parameter()] [string] $EmptyResult,
        # Replaces the first line of the result (the count of compliant objects).
        [Parameter()] [string] $Summary,
        # The heading of the first column. The object type with a capital first letter by default.
        [Parameter()] [string] $ObjectHeader
    )

    $Rows = @($Rows | Where-Object { $_ })
    if ($Rows.Count -eq 0) {
        if ($EmptyResult) {
            Add-MtTestResultDetail -Result $EmptyResult
            return $true
        }
        Add-MtTestResultDetail -SkippedBecause Custom -SkippedCustomReason "No $($ObjectType)s are in scope. Check the connection and the CISESXI9.HostFilter / CISESXI9.VmFilter settings."
        return $null
    }

    $fail = @($Rows | Where-Object Status -EQ 'Fail')
    $review = @($Rows | Where-Object Status -EQ 'Review')
    $pass = @($Rows | Where-Object Status -EQ 'Pass')
    if (-not $ObjectTypePlural) { $ObjectTypePlural = "$($ObjectType)s" }
    $plural = if ($Rows.Count -eq 1) { $ObjectType } else { $ObjectTypePlural }

    $sb = [System.Text.StringBuilder]::new()
    if ($Summary) {
        $null = $sb.AppendLine($Summary)
    } elseif ($fail.Count -gt 0) {
        $null = $sb.AppendLine("❌ $($fail.Count) of $($Rows.Count) $plural $(if ($fail.Count -eq 1) { 'is' } else { 'are' }) not compliant.")
    } elseif ($review.Count -gt 0) {
        $null = $sb.AppendLine("🔍 $($review.Count) of $($Rows.Count) $plural $(if ($review.Count -eq 1) { 'needs' } else { 'need' }) a manual review.")
    } elseif ($Rows.Count -eq 1) {
        $null = $sb.AppendLine("✅ Well done. The $ObjectType is compliant.")
    } else {
        $null = $sb.AppendLine("✅ Well done. All $($Rows.Count) $plural are compliant.")
    }
    $null = $sb.AppendLine()
    if ($Expected) { $null = $sb.AppendLine("**Expected:** $Expected").AppendLine() }
    if ($Note) { $null = $sb.AppendLine($Note).AppendLine() }

    $limit = 500
    $listed = @($fail) + @($review)
    if ($Rows.Count -le 50) { $listed += $pass }
    $hasNote = @($listed | Where-Object { $_.Note }).Count -gt 0
    $typeHeader = if ($ObjectHeader) { $ObjectHeader } else { $ObjectType.Substring(0, 1).ToUpperInvariant() + $ObjectType.Substring(1) }
    if ($hasNote) {
        $null = $sb.AppendLine("| $typeHeader | $ValueHeader | Result | Details |").AppendLine('| --- | --- | --- | --- |')
    } else {
        $null = $sb.AppendLine("| $typeHeader | $ValueHeader | Result |").AppendLine('| --- | --- | --- |')
    }
    foreach ($row in ($listed | Select-Object -First $limit)) {
        $icon = switch ($row.Status) { 'Pass' { '✅ Pass' } 'Fail' { '❌ Fail' } default { '🔍 Review' } }
        $line = "| $(ConvertTo-CisEsxi9MarkdownText $row.Name) | $(ConvertTo-CisEsxi9MarkdownText $row.Value) | $icon |"
        if ($hasNote) { $line += " $(if ($row.Note) { ConvertTo-CisEsxi9MarkdownText $row.Note } else { '' }) |" }
        $null = $sb.AppendLine($line)
    }
    if ($listed.Count -gt $limit) { $null = $sb.AppendLine().AppendLine("…and $($listed.Count - $limit) more not listed.") }
    if ($Rows.Count -gt 50 -and $pass.Count -gt 0) { $null = $sb.AppendLine().AppendLine("$($pass.Count) compliant $(if ($pass.Count -eq 1) { $ObjectType } else { $ObjectTypePlural }) not listed.") }

    if ($fail.Count -gt 0) {
        Add-MtTestResultDetail -Result $sb.ToString()
        return $false
    }
    if ($review.Count -gt 0) {
        Add-MtTestResultDetail -Result $sb.ToString() -Investigate
        return $false
    }
    Add-MtTestResultDetail -Result $sb.ToString()
    $true
}

function Test-CisEsxi9HostCheck {
    <#
    .SYNOPSIS
    Runs a check on every host in scope and reports a row per host.

    .DESCRIPTION
    -GetValue reads the value from a host: param($VMHost, $Context). -Operator and -ExpectedValue judge it, or
    -Evaluate returns Pass, Fail or Review, or @{ Status; Note }: param($Value, $VMHost, $Context). A host whose
    value cannot be read gets a Review row with the error.
    #>
    [CmdletBinding()]
    [OutputType([bool])]
    param(
        [Parameter(Mandatory)] [scriptblock] $GetValue,
        [Parameter()] [string] $Operator,
        [Parameter()] [AllowNull()] [object] $ExpectedValue,
        [Parameter()] [scriptblock] $Evaluate,
        [Parameter()] [string] $Expected,
        [Parameter()] [string] $ValueHeader = 'Value',
        [Parameter()] [string] $Note,
        # Passed to -GetValue and -Evaluate as their last argument.
        [Parameter()] [hashtable] $Context = @{}
    )

    $rows = foreach ($h in (Get-CisEsxi9VMHost)) {
        try {
            $value = $GetValue.InvokeReturnAsIs($h, $Context)
            $status = if ($Evaluate) { $Evaluate.InvokeReturnAsIs($value, $h, $Context) } elseif (Test-CisEsxi9Value -Value $value -Operator $Operator -Expected $ExpectedValue) { 'Pass' } else { 'Fail' }
            $detail = $null
            if ($status -is [hashtable]) { $detail = $status.Note; $status = $status.Status }
            New-CisEsxi9Row -Name $h.Name -Value $value -Status $status -Note $detail
        } catch {
            New-CisEsxi9Row -Name $h.Name -Value $null -Status Review -Note "Could not read the value: $($_.Exception.GetBaseException().Message)"
        }
    }
    Complete-CisEsxi9Check -Rows @($rows) -ObjectType 'host' -Expected $Expected -ValueHeader $ValueHeader -Note $Note
}

function Test-CisEsxi9HostAdvancedSetting {
    <#
    .SYNOPSIS
    Checks a host advanced setting on every host in scope.
    #>
    [CmdletBinding()]
    [OutputType([bool])]
    param(
        [Parameter(Mandatory)] [string] $Name,
        [Parameter(Mandatory)] [string] $Operator,
        [Parameter()] [AllowNull()] [object] $ExpectedValue,
        [Parameter(Mandatory)] [string] $Expected,
        [Parameter()] [string] $Note
    )

    Test-CisEsxi9HostCheck -GetValue { param($h, $c) Get-CisEsxi9HostAdvancedSetting -VMHost $h -Name $c.Name } -Context @{ Name = $Name } `
        -Operator $Operator -ExpectedValue $ExpectedValue -Expected "``$Name`` $Expected" -ValueHeader $Name -Note $Note
}

function Test-CisEsxi9HostService {
    <#
    .SYNOPSIS
    Checks that a host service is stopped and its startup policy is 'Start and stop manually' (off).
    #>
    [CmdletBinding()]
    [OutputType([bool])]
    param(
        [Parameter(Mandatory)] [string] $Key,
        [Parameter(Mandatory)] [string] $Label
    )

    $rows = foreach ($h in (Get-CisEsxi9VMHost)) {
        try {
            $service = Get-CisEsxi9HostService -VMHost $h -Key $Key
            if (-not $service) {
                New-CisEsxi9Row -Name $h.Name -Value 'Not installed' -Status Pass
                continue
            }
            $value = "Running: $($service.Running); Policy: $($service.Policy)"
            $ok = -not $service.Running -and $service.Policy -eq 'off'
            New-CisEsxi9Row -Name $h.Name -Value $value -Status $(if ($ok) { 'Pass' } else { 'Fail' })
        } catch {
            New-CisEsxi9Row -Name $h.Name -Value $null -Status Review -Note "Could not read the service: $($_.Exception.Message)"
        }
    }
    Complete-CisEsxi9Check -Rows @($rows) -ObjectType 'host' -Expected "The $Label service (``$Key``) is stopped and its startup policy is *Start and stop manually* (``off``)." -ValueHeader $Label
}

function Test-CisEsxi9HostEsxCli {
    <#
    .SYNOPSIS
    Checks one value of esxcli output on every host in scope.
    #>
    [CmdletBinding()]
    [OutputType([bool])]
    param(
        [Parameter(Mandatory)] [string] $Command,
        [Parameter()] [hashtable] $Arguments,
        [Parameter()] [string] $Property,
        [Parameter()] [string] $Key,
        [Parameter(Mandatory)] [string] $Operator,
        [Parameter()] [AllowNull()] [object] $ExpectedValue,
        [Parameter(Mandatory)] [string] $Expected,
        [Parameter()] [string] $Note
    )

    $label = if ($Key) { $Key } else { $Property }
    Test-CisEsxi9HostCheck -GetValue {
        param($h, $c)
        Get-CisEsxi9EsxCliValue -VMHost $h -Command $c.Command -Arguments $c.Arguments -Property $c.Property -Key $c.Key
    } -Context @{ Command = $Command; Arguments = $Arguments; Property = $Property; Key = $Key } -Operator $Operator -ExpectedValue $ExpectedValue -Expected $Expected -ValueHeader $label -Note $Note
}

function Test-CisEsxi9SshConfig {
    <#
    .SYNOPSIS
    Checks an SSH daemon setting (esxcli system ssh server config list) on every host in scope.
    #>
    [CmdletBinding()]
    [OutputType([bool])]
    param(
        [Parameter(Mandatory)] [string] $Key,
        [Parameter(Mandatory)] [string] $Operator,
        [Parameter()] [AllowNull()] [object] $ExpectedValue,
        [Parameter(Mandatory)] [string] $Expected
    )

    Test-CisEsxi9HostEsxCli -Command 'system.ssh.server.config.list' -Key $Key -Operator $Operator -ExpectedValue $ExpectedValue -Expected $Expected `
        -Note 'Read with `esxcli system ssh server config list`. The setting applies whether or not SSH is running, so that a host where SSH is enabled for an emergency is still compliant.'
}

function Test-CisEsxi9VmCheck {
    <#
    .SYNOPSIS
    Runs a check on every virtual machine in scope and reports a row per VM.

    .DESCRIPTION
    -GetValue reads the value from a VM view: param($Vm, $Context). -Operator and -ExpectedValue judge it, or
    -Evaluate returns Pass, Fail or Review, or @{ Status; Note }: param($Value, $Vm, $Context). With -MissingIsCompliant a VM that
    does not set the value passes, for settings whose default is the compliant value.
    #>
    [CmdletBinding()]
    [OutputType([bool])]
    param(
        [Parameter(Mandatory)] [scriptblock] $GetValue,
        [Parameter()] [string] $Operator,
        [Parameter()] [AllowNull()] [object] $ExpectedValue,
        [Parameter()] [scriptblock] $Evaluate,
        [Parameter()] [switch] $MissingIsCompliant,
        [Parameter()] [string] $Expected,
        [Parameter()] [string] $ValueHeader = 'Value',
        [Parameter()] [string] $Note,
        # Passed to -GetValue and -Evaluate as their last argument.
        [Parameter()] [hashtable] $Context = @{}
    )

    $rows = foreach ($vm in (Get-CisEsxi9VmView)) {
        try {
            $value = $GetValue.InvokeReturnAsIs($vm, $Context)
            $missing = $null -eq $value -or ($value -is [System.Collections.IDictionary] -and $value.Count -eq 0)
            $status = if ($missing -and $MissingIsCompliant) { 'Pass' }
            elseif ($Evaluate) { $Evaluate.InvokeReturnAsIs($value, $vm, $Context) }
            elseif (Test-CisEsxi9Value -Value $value -Operator $Operator -Expected $ExpectedValue) { 'Pass' }
            else { 'Fail' }
            $detail = $null
            if ($status -is [hashtable]) { $detail = $status.Note; $status = $status.Status }
            New-CisEsxi9Row -Name $vm.Name -Value $value -Status $status -Note $detail
        } catch {
            New-CisEsxi9Row -Name $vm.Name -Value $null -Status Review -Note "Could not read the value: $($_.Exception.GetBaseException().Message)"
        }
    }
    Complete-CisEsxi9Check -Rows @($rows) -ObjectType 'virtual machine' -Expected $Expected -ValueHeader $ValueHeader -Note $Note
}

function Test-CisEsxi9VmSetting {
    <#
    .SYNOPSIS
    Checks a VM advanced setting (ExtraConfig) on every virtual machine in scope.
    #>
    [CmdletBinding()]
    [OutputType([bool])]
    param(
        [Parameter(Mandatory)] [string] $Name,
        [Parameter(Mandatory)] [string] $Operator,
        [Parameter()] [AllowNull()] [object] $ExpectedValue,
        [Parameter()] [switch] $MissingIsCompliant,
        [Parameter(Mandatory)] [string] $Expected,
        [Parameter()] [string] $Note
    )

    Test-CisEsxi9VmCheck -GetValue { param($vm, $c) Get-CisEsxi9VmExtraConfig -Vm $vm -Name $c.Name } -Context @{ Name = $Name } `
        -Operator $Operator -ExpectedValue $ExpectedValue -MissingIsCompliant:$MissingIsCompliant -Expected "``$Name`` $Expected" -ValueHeader $Name -Note $Note
}

function Test-CisEsxi9VmDevice {
    <#
    .SYNOPSIS
    Checks that virtual machines have no virtual device of the given vSphere API types (serial port, floppy, ...).
    #>
    [CmdletBinding()]
    [OutputType([bool])]
    param(
        # vSphere API device type names, such as VirtualSerialPort.
        [Parameter(Mandatory)] [string[]] $DeviceType,
        # The device in words, for the result.
        [Parameter(Mandatory)] [string] $Label,
        # Report a VM that has the device as Review instead of Fail, for devices that may be required.
        [Parameter()] [switch] $ReviewOnly,
        [Parameter()] [string] $Note
    )

    Test-CisEsxi9VmCheck -GetValue {
        param($vm, $c)
        $found = @($vm.Config.Hardware.Device | Where-Object { @($_.PSObject.TypeNames | ForEach-Object { ($_ -split '\.')[-1] }) | Where-Object { $_ -in $c.DeviceType } } | ForEach-Object { $_.DeviceInfo.Label })
        if ($found.Count -eq 0) { 'None' } else { $found }
    } -Evaluate {
        param($value, $vm, $c)
        if ("$value" -eq 'None') { 'Pass' } elseif ($c.ReviewOnly) { 'Review' } else { 'Fail' }
    } -Context @{ DeviceType = $DeviceType; ReviewOnly = [bool]$ReviewOnly } -Expected "No $Label is attached, unless the VM requires it." -ValueHeader $Label -Note $Note
}

function Add-CisEsxi9ManualReview {
    <#
    .SYNOPSIS
    Marks a recommendation that cannot be checked through the vSphere API for manual review.

    .DESCRIPTION
    The test result says why the check is manual and points at the audit procedure in the description. With
    -Rows, the data the pack could read (such as versions or interfaces per host) is listed for the reviewer.
    #>
    [CmdletBinding()]
    [OutputType([bool])]
    param(
        [Parameter(Mandatory)] [string] $Reason,
        [Parameter()] [AllowEmptyCollection()] [object[]] $Rows,
        [Parameter()] [string] $ObjectType = 'host',
        [Parameter()] [string] $ValueHeader = 'Value'
    )

    $text = "🔍 This recommendation needs a manual review. $Reason`n`nFollow the **Audit procedure** above."
    if ($Rows -and @($Rows).Count -gt 0) {
        $null = Complete-CisEsxi9Check -Rows @($Rows | ForEach-Object { $_.Status = 'Review'; $_ }) -ObjectType $ObjectType -ValueHeader $ValueHeader `
            -Summary "🔍 This recommendation needs a manual review. $Reason" -Note 'Follow the **Audit procedure** above.'
        return $false
    }
    Add-MtTestResultDetail -Result $text -Investigate
    $false
}

function Test-CisEsxi9VSwitchSecurity {
    <#
    .SYNOPSIS
    Checks that standard virtual switches and their port groups reject a security policy (forged transmits, MAC changes, promiscuous mode).

    .DESCRIPTION
    A port group that does not override the policy inherits it from its switch and is not listed separately.
    #>
    [CmdletBinding()]
    [OutputType([bool])]
    param(
        # The property of the vSphere API security policy: ForgedTransmits, MacChanges or AllowPromiscuous.
        [Parameter(Mandatory)] [ValidateSet('ForgedTransmits', 'MacChanges', 'AllowPromiscuous')] [string] $Policy,
        [Parameter(Mandatory)] [string] $Label
    )

    $rows = foreach ($h in (Get-CisEsxi9VMHost)) {
        try {
            foreach ($sw in @(Get-VirtualSwitch -VMHost $h -Standard -ErrorAction Stop)) {
                $accept = [bool]$sw.ExtensionData.Spec.Policy.Security.$Policy
                New-CisEsxi9Row -Name "$($h.Name) / $($sw.Name)" -Value $(if ($accept) { 'Accept' } else { 'Reject' }) -Status $(if ($accept) { 'Fail' } else { 'Pass' })
            }
            foreach ($pg in @(Get-VirtualPortGroup -VMHost $h -Standard -ErrorAction Stop)) {
                $override = $pg.ExtensionData.Spec.Policy.Security.$Policy
                if ($null -eq $override) { continue }
                New-CisEsxi9Row -Name "$($h.Name) / $($pg.VirtualSwitchName) / $($pg.Name)" -Value $(if ($override) { 'Accept (override)' } else { 'Reject (override)' }) -Status $(if ($override) { 'Fail' } else { 'Pass' })
            }
        } catch {
            New-CisEsxi9Row -Name $h.Name -Value $null -Status Review -Note "Could not read the virtual switches: $($_.Exception.Message)"
        }
    }
    Complete-CisEsxi9Check -Rows @($rows) -ObjectType 'switch or port group' -ObjectTypePlural 'switches and port groups' -ObjectHeader 'Host / switch / port group' -Expected "$Label is set to Reject on every standard virtual switch and port group." -ValueHeader $Label -EmptyResult '✅ No standard virtual switches are configured on the hosts in scope.'
}

function Test-CisEsxi9PortGroupVlan {
    <#
    .SYNOPSIS
    Checks that no standard port group uses a VLAN ID that is not allowed.
    #>
    [CmdletBinding()]
    [OutputType([bool])]
    param(
        [Parameter(Mandatory)] [int] $DisallowedVlanId,
        [Parameter(Mandatory)] [string] $Label
    )

    $rows = foreach ($h in (Get-CisEsxi9VMHost)) {
        try {
            foreach ($pg in @(Get-VirtualPortGroup -VMHost $h -Standard -ErrorAction Stop)) {
                New-CisEsxi9Row -Name "$($h.Name) / $($pg.VirtualSwitchName) / $($pg.Name)" -Value $pg.VLanId -Status $(if ($pg.VLanId -eq $DisallowedVlanId) { 'Fail' } else { 'Pass' })
            }
        } catch {
            New-CisEsxi9Row -Name $h.Name -Value $null -Status Review -Note "Could not read the port groups: $($_.Exception.Message)"
        }
    }
    Complete-CisEsxi9Check -Rows @($rows) -ObjectType 'port group' -ObjectHeader 'Host / switch / port group' -Expected "No standard port group uses $Label." -ValueHeader 'VLAN ID' -EmptyResult '✅ No standard port groups are configured on the hosts in scope.'
}
