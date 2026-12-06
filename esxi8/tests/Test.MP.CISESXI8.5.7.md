5.7 (L1) Host should reject MAC address changes on standard virtual switches and port groups

MAC address changes on a virtual switch or port group decide whether a VM can change its MAC address and still receive traffic for the new one.

#### Rationale

Accepting MAC changes lets a VM take over another machine's address.

#### Impact

Workloads that change their MAC address on purpose, such as some clustering software, stop working on that port group.

#### Remediation action

```powershell
Get-VirtualSwitch -Standard | Get-SecurityPolicy | Set-SecurityPolicy -MacChanges $false
Get-VirtualPortGroup -Standard | Get-SecurityPolicy | Set-SecurityPolicy -MacChangesInherited $true
```

>Note: This test reads the security policy of every standard virtual switch and its port groups on every ESXi host in scope and fails any that accepts MAC address changes. Distributed switches are not checked.

#### Related links

* [https://docs.vmware.com/en/VMware-vSphere/7.0/com.vmware.vsphere.networking.doc/GUID-891147DD-3E2E-45A1-9B50-7717C3443DD7.html](https://docs.vmware.com/en/VMware-vSphere/7.0/com.vmware.vsphere.networking.doc/GUID-891147DD-3E2E-45A1-9B50-7717C3443DD7.html)
* [MITRE ATT&CK T1557.002: ARP Cache Poisoning](https://attack.mitre.org/techniques/T1557/002/)
* [CIS VMware ESXi 8.0 Benchmark v1.4.0 - Page 162](https://www.cisecurity.org/benchmark/vmware)

<!--- Results --->
%TestResult%
