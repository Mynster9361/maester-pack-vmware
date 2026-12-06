7.6 (L1) Virtual machines must limit console sharing.

`RemoteDisplay.maxConnections` is how many remote console connections a VM accepts at once.

#### Rationale

With more than one, someone else can watch, or take over, an administrator's console session.

#### Impact

A second person cannot open the console while one connection is open.

#### Remediation action

```powershell
Get-VM | ForEach-Object { New-AdvancedSetting -Entity $_ -Name 'RemoteDisplay.maxConnections' -Value '1' -Force -Confirm:$false }
```

In the vSphere Client: select the VM > **Edit Settings** > **Advanced Parameters** (or **VM Options** > **Advanced** > **Edit Configuration**). Set `RemoteDisplay.maxConnections` to `1`. The change takes effect when the VM is powered off and on again.

>Note: This test reads the advanced setting `RemoteDisplay.maxConnections` of every virtual machine in scope and passes when it is 1. A VM that does not set it fails.

#### Related links

* [http://www.ibenit.com/post/85227299008/security-benchmark-hardening-guide-policies-and-profile](http://www.ibenit.com/post/85227299008/security-benchmark-hardening-guide-policies-and-profile)
* [https://docs.vmware.com/en/VMware-vSphere/7.0/com.vmware.vsphere.security.doc/GUID-27A340F5-DE98-41A8-AC73-01ED4949EEF2.html](https://docs.vmware.com/en/VMware-vSphere/7.0/com.vmware.vsphere.security.doc/GUID-27A340F5-DE98-41A8-AC73-01ED4949EEF2.html)
* [https://docs.vmware.com/en/VMware-vSphere/7.0/com.vmware.vsphere.vm_admin.doc/GUID-7FED3B17-E2E9-4360-AAC6-B70F9A9AEB84.html](https://docs.vmware.com/en/VMware-vSphere/7.0/com.vmware.vsphere.vm_admin.doc/GUID-7FED3B17-E2E9-4360-AAC6-B70F9A9AEB84.html)
* [MITRE ATT&CK T1113: Screen Capture](https://attack.mitre.org/techniques/T1113/)
* [MITRE ATT&CK T1563: Remote Service Session Hijacking](https://attack.mitre.org/techniques/T1563/)
* [CIS VMware ESXi 8.0 Benchmark v1.4.0 - Page 227](https://www.cisecurity.org/benchmark/vmware)

<!--- Results --->
%TestResult%
