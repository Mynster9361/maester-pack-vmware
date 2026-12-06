7.29 (L2) Virtual machines should have virtual machine hardware version 19 or newer

The virtual hardware version decides which virtual devices and security features a VM can use. Version 19 is the first that supports, among others, current guest security features of vSphere 7.0 Update 2 and later.

#### Rationale

Older hardware versions lack security features and fixes that newer versions have.

#### Impact

Upgrading needs the VM powered off, and the VM can then only run on hosts that support the new version.

#### Remediation action

```powershell
Get-VM <vm> | Set-VM -HardwareVersion vmx-19 -Confirm:$false
```

The VM must be powered off. Take a snapshot or backup first.

>Note: This test reads the virtual hardware version of every virtual machine in scope and passes when it is vmx-19 or later.

#### Related links

* [https://knowledge.broadcom.com/external/article/315390](https://knowledge.broadcom.com/external/article/315390)
* [https://knowledge.broadcom.com/external/article?legacyId=2007240](https://knowledge.broadcom.com/external/article?legacyId=2007240)
* [MITRE ATT&CK T1611: Escape to Host](https://attack.mitre.org/techniques/T1611/)
* [CIS VMware ESXi 8.0 Benchmark v1.4.0 - Page 274](https://www.cisecurity.org/benchmark/vmware)

<!--- Results --->
%TestResult%
