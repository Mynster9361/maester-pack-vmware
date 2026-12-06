7.18 (L1) Virtual machines must deactivate console copy operations

`isolation.tools.copy.disable` turns off copying from the guest to the remote console's clipboard.

#### Rationale

Copying out of the console is a way to take data out of a VM.

#### Impact

Users cannot copy text from the VM's console to their machine.

#### Remediation action

```powershell
Get-VM | ForEach-Object { New-AdvancedSetting -Entity $_ -Name 'isolation.tools.copy.disable' -Value 'TRUE' -Force -Confirm:$false }
```

In the vSphere Client: select the VM > **Edit Settings** > **Advanced Parameters** (or **VM Options** > **Advanced** > **Edit Configuration**). Set `isolation.tools.copy.disable` to `TRUE`. The change takes effect when the VM is powered off and on again.

>Note: This test reads the advanced setting `isolation.tools.copy.disable` of every virtual machine in scope and passes when it is TRUE or not set. A VM that does not set it passes, because the default is compliant.

#### Related links

* [https://docs.vmware.com/en/VMware-vSphere/7.0/com.vmware.vsphere.security.doc/GUID-367D02C1-B71F-4AC3-AA05-85033136A667.html](https://docs.vmware.com/en/VMware-vSphere/7.0/com.vmware.vsphere.security.doc/GUID-367D02C1-B71F-4AC3-AA05-85033136A667.html)
* [https://docs.vmware.com/en/VMware-vSphere/7.0/com.vmware.vsphere.security.doc/GUID-52188148-C579-4F6A-8335-CFBCE0DD2167.html](https://docs.vmware.com/en/VMware-vSphere/7.0/com.vmware.vsphere.security.doc/GUID-52188148-C579-4F6A-8335-CFBCE0DD2167.html)
* [MITRE ATT&CK T1115: Clipboard Data](https://attack.mitre.org/techniques/T1115/)
* [CIS VMware ESXi 9.0 Benchmark v1.0.0 - Page 249](https://www.cisecurity.org/benchmark/vmware)

<!--- Results --->
%TestResult%
