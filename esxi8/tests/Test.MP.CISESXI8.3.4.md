3.4 (L1) Host must deactivate SLP

The Service Location Protocol daemon (`slpd`) lets other systems find services on the host. Very few environments use it.

#### Rationale

OpenSLP on ESXi has had several critical remote vulnerabilities, used at scale by the ESXiArgs ransomware. Keeping the service off removes that attack surface.

#### Impact

CIM clients that find hosts through SLP need the host's address instead.

#### Remediation action

```powershell
$service = Get-VMHost | Get-VMHostService | Where-Object Key -eq 'slpd'
$service | Set-VMHostService -Policy Off -Confirm:$false
$service | Stop-VMHostService -Confirm:$false
```

In the vSphere Client: select the host > **Configure** > **System** > **Services** > **SLP**: **Stop**, then **Edit Startup Policy** > **Start and stop manually**.

>Note: This test reads the SLP service (`slpd`) on every ESXi host in scope and passes when it is stopped and set to *Start and stop manually*.

#### Related links

* [https://knowledge.broadcom.com/external/article/435932](https://knowledge.broadcom.com/external/article/435932)
* [https://knowledge.broadcom.com/external/article/313159](https://knowledge.broadcom.com/external/article/313159)
* [MITRE ATT&CK T1210: Exploitation of Remote Services](https://attack.mitre.org/techniques/T1210/)
* [MITRE ATT&CK T1190: Exploit Public-Facing Application](https://attack.mitre.org/techniques/T1190/)
* [CIS VMware ESXi 8.0 Benchmark v1.4.0 - Page 78](https://www.cisecurity.org/benchmark/vmware)

<!--- Results --->
%TestResult%
