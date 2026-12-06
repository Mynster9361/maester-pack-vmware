5.8 (L1) Host should reject promiscuous mode requests on standard virtual switches and port groups

Promiscuous mode on a virtual switch or port group decides whether a VM can see all the traffic on that switch, not only its own.

#### Rationale

A VM in promiscuous mode can read other VMs' traffic.

#### Impact

Network monitoring or intrusion detection VMs that need to see all traffic need a port group of their own with promiscuous mode allowed.

#### Remediation action

```powershell
Get-VirtualSwitch -Standard | Get-SecurityPolicy | Set-SecurityPolicy -AllowPromiscuous $false
Get-VirtualPortGroup -Standard | Get-SecurityPolicy | Set-SecurityPolicy -AllowPromiscuousInherited $true
```

>Note: This test reads the security policy of every standard virtual switch and its port groups on every ESXi host in scope and fails any that accepts promiscuous mode. Distributed switches are not checked.

#### Related links

* [https://docs.vmware.com/en/VMware-vSphere/7.0/com.vmware.vsphere.networking.doc/GUID-891147DD-3E2E-45A1-9B50-7717C3443DD7.html](https://docs.vmware.com/en/VMware-vSphere/7.0/com.vmware.vsphere.networking.doc/GUID-891147DD-3E2E-45A1-9B50-7717C3443DD7.html)
* [MITRE ATT&CK T1040: Network Sniffing](https://attack.mitre.org/techniques/T1040/)
* [CIS VMware ESXi 9.0 Benchmark v1.0.0 - Page 165](https://www.cisecurity.org/benchmark/vmware)

<!--- Results --->
%TestResult%
