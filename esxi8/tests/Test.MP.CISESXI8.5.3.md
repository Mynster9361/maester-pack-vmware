5.3 (L1) Host must restrict use of the dvFilter network API

The dvFilter network API lets a security appliance VM inspect the traffic of other VMs on the host. `Net.DVFilterBindIpAddress` is the address the appliance uses.

#### Rationale

When no appliance uses the API, an address there means traffic could be sent to a VM you don't expect.

#### Impact

Don't clear it while an approved appliance uses it.

#### Remediation action

When no appliance uses the API:

```powershell
Get-VMHost | Get-AdvancedSetting -Name 'Net.DVFilterBindIpAddress' | Set-AdvancedSetting -Value '' -Confirm:$false
```

>Note: This test reads `Net.DVFilterBindIpAddress` on every ESXi host in scope. It passes when the setting is empty and asks for a review when it is set, because an approved dvFilter appliance needs it.

#### Related links

* [https://docs.vmware.com/en/VMware-vSphere/6.7/com.vmware.vsphere.security.doc/GUID-CD0783C9-1734-4B9A-B821-ED17A77B0206.html?hWord=N4IghgNiBcICYDcCWAzJEAuBTATiAvkA](https://docs.vmware.com/en/VMware-vSphere/6.7/com.vmware.vsphere.security.doc/GUID-CD0783C9-1734-4B9A-B821-ED17A77B0206.html?hWord=N4IghgNiBcICYDcCWAzJEAuBTATiAvkA)
* [MITRE ATT&CK T1040: Network Sniffing](https://attack.mitre.org/techniques/T1040/)
* [MITRE ATT&CK T1557: Adversary-in-the-Middle](https://attack.mitre.org/techniques/T1557/)
* [CIS VMware ESXi 8.0 Benchmark v1.4.0 - Page 154](https://www.cisecurity.org/benchmark/vmware)

<!--- Results --->
%TestResult%
