7.9 (L1) Virtual machines must prevent unauthorized connection of devices

`isolation.device.connectable.disable` stops a user or process inside the guest from connecting removable devices (CD/DVD, floppy, network) through VMware Tools.

#### Rationale

Without it, the guest can connect devices that were left disconnected on purpose.

#### Impact

Users in the guest cannot connect devices through the VMware Tools menu.

#### Remediation action

```powershell
Get-VM | ForEach-Object { New-AdvancedSetting -Entity $_ -Name 'isolation.device.connectable.disable' -Value 'TRUE' -Force -Confirm:$false }
```

In the vSphere Client: select the VM > **Edit Settings** > **Advanced Parameters** (or **VM Options** > **Advanced** > **Edit Configuration**). Set `isolation.device.connectable.disable` to `TRUE`. The change takes effect when the VM is powered off and on again.

>Note: This test reads the advanced setting `isolation.device.connectable.disable` of every virtual machine in scope and passes when it is TRUE. A VM that does not set it fails.

#### Related links

* [https://docs.vmware.com/en/VMware-vSphere/7.0/com.vmware.vsphere.security.doc/GUID-F88A5FED-552B-44F9-A168-C62D9306DBD6.html](https://docs.vmware.com/en/VMware-vSphere/7.0/com.vmware.vsphere.security.doc/GUID-F88A5FED-552B-44F9-A168-C62D9306DBD6.html)
* [MITRE ATT&CK T1200: Hardware Additions](https://attack.mitre.org/techniques/T1200/)
* [MITRE ATT&CK T1091: Replication Through Removable Media](https://attack.mitre.org/techniques/T1091/)
* [MITRE ATT&CK T1052: Exfiltration Over Physical Medium](https://attack.mitre.org/techniques/T1052/)
* [CIS VMware ESXi 9.0 Benchmark v1.0.0 - Page 231](https://www.cisecurity.org/benchmark/vmware)

<!--- Results --->
%TestResult%
