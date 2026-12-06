6.5.8 (L1) Host SSH daemon, if enabled, must ignore .rhosts files

`IgnoreRhosts` makes the SSH daemon ignore .rhosts and .shosts files, an old way to trust users from other hosts.

#### Rationale

Trust through .rhosts files lets someone sign in without a password from a host they control.

#### Impact

None expected.

#### Remediation action

```powershell
$esxcli = Get-EsxCli -VMHost (Get-VMHost <host>) -V2
$esxcli.system.ssh.server.config.set.Invoke(@{ keyword = 'ignorerhosts'; value = 'yes' })
```

Or on the host: `esxcli system ssh server config set -k ignorerhosts -v yes` (ESXi 8.0 Update 1 or later). The SSH daemon reads it the next time it starts.

>Note: This test reads `ignorerhosts` from `esxcli system ssh server config list` on every ESXi host in scope and passes when IgnoreRhosts is yes. ESXi 8.0 Update 1 or later is needed to read the SSH daemon configuration.

>Permission: this test needs more than the Read-only role, because it reads data that ESXi gives only to a role with `Global.Settings` in addition to Read-only. `Global.Settings` also allows changing settings, so it is not part of the read-only role. With a read-only account it asks for a manual review and names the privilege. It is tagged `Extended`: leave it out with `Invoke-Maester -ExcludeTag Extended`.

#### Related links

* [https://developer.broadcom.com/xapis/esxcli-command-reference/latest/namespace/esxcli_system.html](https://developer.broadcom.com/xapis/esxcli-command-reference/latest/namespace/esxcli_system.html)
* [https://developer.broadcom.com/tools/esxcli/latest/](https://developer.broadcom.com/tools/esxcli/latest/)
* [MITRE ATT&CK T1078: Valid Accounts](https://attack.mitre.org/techniques/T1078/)
* [MITRE ATT&CK T1021.004: SSH](https://attack.mitre.org/techniques/T1021/004/)
* [CIS VMware ESXi 8.0 Benchmark v1.4.0 - Page 206](https://www.cisecurity.org/benchmark/vmware)

<!--- Results --->
%TestResult%
