5.6 (L1) Host should reject forged transmits on standard virtual switches and port groups

Forged transmits on a virtual switch or port group decide whether a VM can send frames with a source MAC address other than its own.

#### Rationale

Accepting forged transmits lets a VM pretend to be another machine on the network, for example to intercept its traffic.

#### Impact

Workloads that send traffic for other MAC addresses on purpose, such as some nested ESXi or clustering setups, stop working on that port group.

#### Remediation action

```powershell
Get-VirtualSwitch -Standard | Get-SecurityPolicy | Set-SecurityPolicy -ForgedTransmits $false
Get-VirtualPortGroup -Standard | Get-SecurityPolicy | Set-SecurityPolicy -ForgedTransmitsInherited $true
```

>Note: This test reads the security policy of every standard virtual switch and its port groups on every ESXi host in scope and fails any that accepts forged transmits. Distributed switches are not checked.

#### Related links

* [https://docs.vmware.com/en/VMware-vSphere/8.0/vsphere-security/GUID-3507432E-AFEA-4B6B-B404-17A020575358.html#GUID-7DC6486F-5400-44DF-8A62-6273798A2F80](https://docs.vmware.com/en/VMware-vSphere/8.0/vsphere-security/GUID-3507432E-AFEA-4B6B-B404-17A020575358.html#GUID-7DC6486F-5400-44DF-8A62-6273798A2F80)
* [MITRE ATT&CK T1557.002: ARP Cache Poisoning](https://attack.mitre.org/techniques/T1557/002/)
* [MITRE ATT&CK T1040: Network Sniffing](https://attack.mitre.org/techniques/T1040/)
* [CIS VMware ESXi 9.0 Benchmark v1.0.0 - Page 161](https://www.cisecurity.org/benchmark/vmware)

<!--- Results --->
%TestResult%
