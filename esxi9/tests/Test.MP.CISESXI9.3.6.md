3.6 (L1) Host should deactivate SNMP

The SNMP agent lets monitoring systems read the host's status and receive traps from it.

#### Rationale

SNMP, especially v1 and v2c with community strings, is a weak protocol that can leak configuration. Turn it off unless your monitoring needs it.

#### Impact

Monitoring that reads the host over SNMP or waits for its traps stops working.

#### Remediation action

```powershell
$esxcli = Get-EsxCli -VMHost (Get-VMHost <host>) -V2
$esxcli.system.snmp.set.Invoke(@{ enable = $false })
```

Or on the host: `esxcli system snmp set --enable false`. If SNMP is needed, recommendation 6.4.1 covers how to limit it.

>Note: This test reads `esxcli system snmp get` on every ESXi host in scope and passes when SNMP is disabled. If SNMP is required, document the exception; recommendation 6.4.1 covers its hardening.

#### Related links

* [https://docs.vmware.com/en/VMware-vSphere/8.0/vsphere-security/GUID-4309DE28-AFB6-4B2D-A8EA-A38D36A8C6E6.html?hWord=N4IghgNiBcIM4DsC2AHEBfIA](https://docs.vmware.com/en/VMware-vSphere/8.0/vsphere-security/GUID-4309DE28-AFB6-4B2D-A8EA-A38D36A8C6E6.html?hWord=N4IghgNiBcIM4DsC2AHEBfIA)
* [https://knowledge.broadcom.com/external/article/432921](https://knowledge.broadcom.com/external/article/432921)
* [https://developer.broadcom.com/xapis/esxcli-command-reference/latest/namespace/esxcli_system.html](https://developer.broadcom.com/xapis/esxcli-command-reference/latest/namespace/esxcli_system.html)
* [https://developer.broadcom.com/tools/esxcli/latest/](https://developer.broadcom.com/tools/esxcli/latest/)
* [MITRE ATT&CK T1602.001: SNMP (MIB Dump)](https://attack.mitre.org/techniques/T1602/001/)
* [MITRE ATT&CK T1046: Network Service Discovery](https://attack.mitre.org/techniques/T1046/)
* [CIS VMware ESXi 9.0 Benchmark v1.0.0 - Page 80](https://www.cisecurity.org/benchmark/vmware)

<!--- Results --->
%TestResult%
