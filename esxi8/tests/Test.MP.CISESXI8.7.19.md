7.19 (L1) Virtual machines must deactivate console paste operations

`isolation.tools.paste.disable` turns off pasting from the remote console's clipboard into the guest.

#### Rationale

Pasting into the console is a way to bring data or commands into a VM.

#### Impact

Users cannot paste text into the VM's console.

#### Remediation action

```powershell
Get-VM | ForEach-Object { New-AdvancedSetting -Entity $_ -Name 'isolation.tools.paste.disable' -Value 'TRUE' -Force -Confirm:$false }
```

In the vSphere Client: select the VM > **Edit Settings** > **Advanced Parameters** (or **VM Options** > **Advanced** > **Edit Configuration**). Set `isolation.tools.paste.disable` to `TRUE`. The change takes effect when the VM is powered off and on again.

>Note: This test reads the advanced setting `isolation.tools.paste.disable` of every virtual machine in scope and passes when it is TRUE or not set. A VM that does not set it passes, because the default is compliant.

#### Related links

* [https://docs.vmware.com/en/VMware-Tools/10.3.0/com.vmware.vsphere.vmwaretools.doc/GUID-685722FA-9009-439C-9142-18A9E7C592EA.html?hWord=N4IghgNiBcIMoFMDGBXATgSwC4E8AEAwgPYB2AzhgCYJphYall4BmRahpzGA5uhidzwA1ALIB3MGgR4AKkSIQyIAL5A](https://docs.vmware.com/en/VMware-Tools/10.3.0/com.vmware.vsphere.vmwaretools.doc/GUID-685722FA-9009-439C-9142-18A9E7C592EA.html?hWord=N4IghgNiBcIMoFMDGBXATgSwC4E8AEAwgPYB2AzhgCYJphYall4BmRahpzGA5uhidzwA1ALIB3MGgR4AKkSIQyIAL5A)
* [https://docs.vmware.com/en/VMware-vSphere/7.0/com.vmware.vsphere.security.doc/GUID-367D02C1-B71F-4AC3-AA05-85033136A667.html](https://docs.vmware.com/en/VMware-vSphere/7.0/com.vmware.vsphere.security.doc/GUID-367D02C1-B71F-4AC3-AA05-85033136A667.html)
* [MITRE ATT&CK T1115: Clipboard Data](https://attack.mitre.org/techniques/T1115/)
* [MITRE ATT&CK T1105: Ingress Tool Transfer](https://attack.mitre.org/techniques/T1105/)
* [CIS VMware ESXi 8.0 Benchmark v1.4.0 - Page 253](https://www.cisecurity.org/benchmark/vmware)

<!--- Results --->
%TestResult%
