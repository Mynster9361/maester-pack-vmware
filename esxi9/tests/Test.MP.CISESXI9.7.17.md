7.17 (L1) Virtual machines must deactivate console drag and drop operations

`isolation.tools.dnd.disable` turns off drag and drop between the remote console and the guest.

#### Rationale

Drag and drop is a way to copy files into or out of a VM past the usual controls.

#### Impact

Users cannot drag files between their machine and the VM's console.

#### Remediation action

```powershell
Get-VM | ForEach-Object { New-AdvancedSetting -Entity $_ -Name 'isolation.tools.dnd.disable' -Value 'TRUE' -Force -Confirm:$false }
```

In the vSphere Client: select the VM > **Edit Settings** > **Advanced Parameters** (or **VM Options** > **Advanced** > **Edit Configuration**). Set `isolation.tools.dnd.disable` to `TRUE`. The change takes effect when the VM is powered off and on again.

>Note: This test reads the advanced setting `isolation.tools.dnd.disable` of every virtual machine in scope and passes when it is TRUE or not set. A VM that does not set it passes, because the default is compliant.

#### Related links

* [MITRE ATT&CK T1105: Ingress Tool Transfer](https://attack.mitre.org/techniques/T1105/)
* [MITRE ATT&CK T1048: Exfiltration Over Alternative Protocol](https://attack.mitre.org/techniques/T1048/)
* [CIS VMware ESXi 9.0 Benchmark v1.0.0 - Page 247](https://www.cisecurity.org/benchmark/vmware)

<!--- Results --->
%TestResult%
