3.5 (L1) Host must deactivate CIM

The CIM server (WBEM) gives hardware monitoring tools information about the host's health and components.

#### Rationale

CIM is another network service with its own vulnerabilities. Hosts that are monitored in other ways don't need it.

#### Impact

Hardware monitoring tools that read the host over CIM stop working. vCenter Server's own hardware health monitoring may use it too; check before turning it off.

#### Remediation action

```powershell
$esxcli = Get-EsxCli -VMHost (Get-VMHost <host>) -V2
$esxcli.system.wbem.set.Invoke(@{ enable = $false })
```

Or on the host: `esxcli system wbem set --enable false`. If CIM is needed, recommendation 6.1.1 covers who can use it.

>Note: This test reads `esxcli system wbem get` on every ESXi host in scope and passes when CIM (WBEM) is disabled. The state of the CIM service alone is not enough: WBEM can be enabled while the service shows as stopped.

#### Related links

* [https://knowledge.broadcom.com/external/article/313159](https://knowledge.broadcom.com/external/article/313159)
* [https://knowledge.broadcom.com/external/article/396097](https://knowledge.broadcom.com/external/article/396097)
* [MITRE ATT&CK T1210: Exploitation of Remote Services](https://attack.mitre.org/techniques/T1210/)
* [MITRE ATT&CK T1046: Network Service Discovery](https://attack.mitre.org/techniques/T1046/)
* [CIS VMware ESXi 9.0 Benchmark v1.0.0 - Page 78](https://www.cisecurity.org/benchmark/vmware)

<!--- Results --->
%TestResult%
