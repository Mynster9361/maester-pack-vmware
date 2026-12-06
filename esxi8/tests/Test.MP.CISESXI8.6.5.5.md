6.5.5 (L1) Host SSH daemon, if enabled, must set a timeout count on idle sessions

`ClientAliveCountMax` is how many keep-alive messages the SSH daemon sends without an answer before it closes the session. With `ClientAliveInterval` (6.5.6), it decides how soon a dead or idle connection closes.

#### Rationale

Closing sessions that no longer answer frees them and keeps them from being taken over.

#### Impact

Sessions over unreliable networks may close sooner.

#### Remediation action

```powershell
$esxcli = Get-EsxCli -VMHost (Get-VMHost <host>) -V2
$esxcli.system.ssh.server.config.set.Invoke(@{ keyword = 'clientalivecountmax'; value = '3' })
```

Or on the host: `esxcli system ssh server config set -k clientalivecountmax -v 3` (ESXi 8.0 Update 1 or later). The SSH daemon reads it the next time it starts.

>Note: This test reads `clientalivecountmax` from `esxcli system ssh server config list` on every ESXi host in scope and passes when it is between 1 and the approved value (default 3, set `MaximumCount` in `TestSettings`).

>Permission: this test needs more than the Read-only role, because it reads data that ESXi gives only to a role with `Global.Settings` in addition to Read-only. `Global.Settings` also allows changing settings, so it is not part of the read-only role. With a read-only account it asks for a manual review and names the privilege. It is tagged `Extended`: leave it out with `Invoke-Maester -ExcludeTag Extended`.

#### Related links

* [MITRE ATT&CK T1563.001: SSH Hijacking](https://attack.mitre.org/techniques/T1563/001/)
* [CIS VMware ESXi 8.0 Benchmark v1.4.0 - Page 200](https://www.cisecurity.org/benchmark/vmware)

<!--- Results --->
%TestResult%
