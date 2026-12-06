4.3 (L1) Host must log sufficient information for events

Each log on the host is rotated: when it reaches a set size, ESXi starts a new file and keeps a set number of old ones.

#### Rationale

When logs rotate too soon, the events of an incident may be gone from the host before anyone looks.

#### Impact

Bigger and more log files use more space on the log location.

#### Audit procedure

On each host, run `esxcli system syslog config get` and `esxcli system syslog config logger list`, and check that the rotation size and number of rotations keep the logs as long as your log retention policy needs. The defaults of each host are listed below.

#### Remediation action

Raise the rotation for the logs you need, for example:

```powershell
$esxcli = Get-EsxCli -VMHost (Get-VMHost <host>) -V2
$esxcli.system.syslog.config.logger.set.Invoke(@{ id = 'hostd'; rotate = 20; size = 10240 })
$esxcli.system.syslog.reload.Invoke()
```

>Note: This recommendation cannot be fully checked through the vSphere API, so the test asks for a manual review. What is sufficient depends on your log retention and investigation needs. The rotation settings of each host are listed below; also review `esxcli system syslog config logger list`.

#### Related links

* [MITRE ATT&CK T1070: Indicator Removal](https://attack.mitre.org/techniques/T1070/)
* [CIS VMware ESXi 9.0 Benchmark v1.0.0 - Page 131](https://www.cisecurity.org/benchmark/vmware)

<!--- Results --->
%TestResult%
