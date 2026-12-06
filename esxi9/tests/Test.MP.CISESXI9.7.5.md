7.5 (L1) Virtual machines must be configured to lock when the last console connection is closed

`tools.guest.desktop.autolock` makes VMware Tools lock the guest's desktop when the last remote console connection closes.

#### Rationale

A console session left signed in can be picked up by the next person who opens the VM's console.

#### Impact

Users sign in to the guest again after reopening the console.

#### Remediation action

```powershell
Get-VM | ForEach-Object { New-AdvancedSetting -Entity $_ -Name 'tools.guest.desktop.autolock' -Value 'TRUE' -Force -Confirm:$false }
```

In the vSphere Client: select the VM > **Edit Settings** > **Advanced Parameters** (or **VM Options** > **Advanced** > **Edit Configuration**). Set `tools.guest.desktop.autolock` to `TRUE`. The change takes effect when the VM is powered off and on again.

>Note: This test reads the advanced setting `tools.guest.desktop.autolock` of every virtual machine in scope and passes when it is TRUE. A VM that does not set it fails.

#### Related links

* [MITRE ATT&CK T1563: Remote Service Session Hijacking](https://attack.mitre.org/techniques/T1563/)
* [CIS VMware ESXi 9.0 Benchmark v1.0.0 - Page 222](https://www.cisecurity.org/benchmark/vmware)

<!--- Results --->
%TestResult%
