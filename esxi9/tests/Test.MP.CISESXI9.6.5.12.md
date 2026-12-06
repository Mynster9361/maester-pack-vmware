6.5.12 (L1) Host SSH daemon, if enabled, must not permit user environment settings

`PermitUserEnvironment` lets users set environment variables for their SSH sessions from files in their home folder.

#### Rationale

User-set environment variables can change how commands run, for example to load other code.

#### Impact

None expected.

#### Remediation action

```powershell
$esxcli = Get-EsxCli -VMHost (Get-VMHost <host>) -V2
$esxcli.system.ssh.server.config.set.Invoke(@{ keyword = 'permituserenvironment'; value = 'no' })
```

Or on the host: `esxcli system ssh server config set -k permituserenvironment -v no` (ESXi 8.0 Update 1 or later). The SSH daemon reads it the next time it starts.

>Note: This test reads `permituserenvironment` from `esxcli system ssh server config list` on every ESXi host in scope and passes when PermitUserEnvironment is no. ESXi 8.0 Update 1 or later is needed to read the SSH daemon configuration.

>Permission: this test needs more than the Read-only role, because it reads data that ESXi gives only to a role with `Global.Settings` in addition to Read-only. `Global.Settings` also allows changing settings, so it is not part of the read-only role. With a read-only account it asks for a manual review and names the privilege. It is tagged `Extended`: leave it out with `Invoke-Maester -ExcludeTag Extended`.

#### Related links

* [https://developer.broadcom.com/xapis/esxcli-command-reference/latest/namespace/esxcli_system.html](https://developer.broadcom.com/xapis/esxcli-command-reference/latest/namespace/esxcli_system.html)
* [MITRE ATT&CK T1546.004: Unix Shell Configuration Modification](https://attack.mitre.org/techniques/T1546/004/)
* [CIS VMware ESXi 9.0 Benchmark v1.0.0 - Page 211](https://www.cisecurity.org/benchmark/vmware)

<!--- Results --->
%TestResult%
