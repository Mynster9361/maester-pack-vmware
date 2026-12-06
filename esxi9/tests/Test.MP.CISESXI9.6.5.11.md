6.5.11 (L1) Host SSH daemon, if enabled, must not permit tunnels

`PermitTunnel` decides whether SSH sessions can create network tunnels (tun devices) through the host.

#### Rationale

A tunnel through the hypervisor connects networks that should be kept apart.

#### Impact

None expected.

#### Remediation action

```powershell
$esxcli = Get-EsxCli -VMHost (Get-VMHost <host>) -V2
$esxcli.system.ssh.server.config.set.Invoke(@{ keyword = 'permittunnel'; value = 'no' })
```

Or on the host: `esxcli system ssh server config set -k permittunnel -v no` (ESXi 8.0 Update 1 or later). The SSH daemon reads it the next time it starts.

>Note: This test reads `permittunnel` from `esxcli system ssh server config list` on every ESXi host in scope and passes when PermitTunnel is no. ESXi 8.0 Update 1 or later is needed to read the SSH daemon configuration.

>Permission: this test needs more than the Read-only role, because it reads data that ESXi gives only to a role with `Global.Settings` in addition to Read-only. `Global.Settings` also allows changing settings, so it is not part of the read-only role. With a read-only account it asks for a manual review and names the privilege. It is tagged `Extended`: leave it out with `Invoke-Maester -ExcludeTag Extended`.

#### Related links

* [https://developer.broadcom.com/xapis/esxcli-command-reference/latest/namespace/esxcli_system.html](https://developer.broadcom.com/xapis/esxcli-command-reference/latest/namespace/esxcli_system.html)
* [https://developer.broadcom.com/tools/esxcli/latest/](https://developer.broadcom.com/tools/esxcli/latest/)
* [MITRE ATT&CK T1572: Protocol Tunneling](https://attack.mitre.org/techniques/T1572/)
* [CIS VMware ESXi 9.0 Benchmark v1.0.0 - Page 209](https://www.cisecurity.org/benchmark/vmware)

<!--- Results --->
%TestResult%
