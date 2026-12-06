3.9 (L1) Host must automatically deactivate shell services

`UserVars.ESXiShellTimeOut` stops the ESXi Shell and SSH services the given number of seconds after they were started. Sessions that are already open stay open.

#### Rationale

A shell or SSH service started for a task and then forgotten stays reachable. The timeout turns it off again on its own.

#### Impact

An administrator who needs the shell longer starts it again.

#### Remediation action

```powershell
Get-VMHost | Get-AdvancedSetting -Name 'UserVars.ESXiShellTimeOut' | Set-AdvancedSetting -Value 3600 -Confirm:$false
```

In the vSphere Client: select the host > **Configure** > **System** > **Advanced System Settings** > **Edit**, and filter for `UserVars.ESXiShellTimeOut`.

>Note: This test reads `UserVars.ESXiShellTimeOut` on every ESXi host in scope and passes when it is between 1 and 3600 seconds. 0 turns the timeout off and fails.

#### Related links

* [https://docs.vmware.com/en/VMware-vSphere/7.0/com.vmware.vsphere.security.doc/GUID-6E1ECA4D-B617-4D42-B40B-71E4C83DEEFB.html](https://docs.vmware.com/en/VMware-vSphere/7.0/com.vmware.vsphere.security.doc/GUID-6E1ECA4D-B617-4D42-B40B-71E4C83DEEFB.html)
* [https://docs.vmware.com/en/VMware-vSphere/7.0/com.vmware.vsphere.security.doc/GUID-B314F79B-2BDD-4D68-8096-F009B87ACB33.html](https://docs.vmware.com/en/VMware-vSphere/7.0/com.vmware.vsphere.security.doc/GUID-B314F79B-2BDD-4D68-8096-F009B87ACB33.html)
* [http://kb.vmware.com/kb/2004746](http://kb.vmware.com/kb/2004746)
* [https://docs.vmware.com/en/VMware-vSphere/7.0/com.vmware.vsphere.security.doc/GUID-94F0C54F-05E3-4E16-8027-0280B9ED1009.html](https://docs.vmware.com/en/VMware-vSphere/7.0/com.vmware.vsphere.security.doc/GUID-94F0C54F-05E3-4E16-8027-0280B9ED1009.html)
* [MITRE ATT&CK T1021.004: SSH](https://attack.mitre.org/techniques/T1021/004/)
* [MITRE ATT&CK T1059.012: Hypervisor CLI](https://attack.mitre.org/techniques/T1059/012/)
* [CIS VMware ESXi 8.0 Benchmark v1.4.0 - Page 88](https://www.cisecurity.org/benchmark/vmware)

<!--- Results --->
%TestResult%
