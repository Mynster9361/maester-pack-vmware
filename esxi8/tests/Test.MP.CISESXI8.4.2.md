4.2 (L1) Host must transmit system logs to a remote log collector

`Syslog.global.logHost` sends the host's logs to one or more remote log collectors.

#### Rationale

Logs that exist only on the host can be deleted by an attacker who takes it over. A copy on a central collector survives, and can be searched with the logs of other systems.

#### Impact

The host needs network access to the collector, and the syslog firewall rule must be enabled.

#### Remediation action

```powershell
Get-VMHost | Get-AdvancedSetting -Name 'Syslog.global.logHost' | Set-AdvancedSetting -Value 'ssl://syslog.contoso.local:1514' -Confirm:$false
Get-VMHost | Get-VMHostFirewallException | Where-Object Name -eq 'syslog' | Set-VMHostFirewallException -Enabled $true
```

List your collectors in `CISESXI8.SyslogHosts`.

>Note: This test reads `Syslog.global.logHost` on every ESXi host in scope and passes when a remote collector is set and, when the `CISESXI8.SyslogHosts` setting lists approved collectors, at least one of them is used.

#### Related links

* [https://docs.vmware.com/en/VMware-vSphere/8.0/vsphere-security/GUID-F35D7005-58EB-48AC-99D5-B9942EB2A8EF.html?hWord=N4IghgNiBcIM4E84QPYHMQF8g](https://docs.vmware.com/en/VMware-vSphere/8.0/vsphere-security/GUID-F35D7005-58EB-48AC-99D5-B9942EB2A8EF.html?hWord=N4IghgNiBcIM4E84QPYHMQF8g)
* [MITRE ATT&CK T1685.006: Clear Linux or Mac System Logs](https://attack.mitre.org/techniques/T1685/006/)
* [MITRE ATT&CK T1070: Indicator Removal](https://attack.mitre.org/techniques/T1070/)
* [CIS VMware ESXi 8.0 Benchmark v1.4.0 - Page 128](https://www.cisecurity.org/benchmark/vmware)

<!--- Results --->
%TestResult%
