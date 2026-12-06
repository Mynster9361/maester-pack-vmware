8.9 (L2) VMware Tools must deactivate Appinfo information gathering unless required

AppInfo makes VMware Tools collect a list of the applications running in the guest and report it to vCenter Server. `[appinfo] disabled` turns it off.

#### Rationale

The list tells anyone who can read the VM's properties what software runs inside it, which helps an attacker plan.

#### Impact

Tools that read the application list from vCenter Server see nothing for this VM.

#### Audit procedure

In each guest operating system, run `vmware-toolbox-cmd config get appinfo disabled` (`VMwareToolboxCmd.exe` on Windows) and check that it returns `true`. A key that is not set uses the VMware Tools default.

#### Remediation action

Set it in each guest's VMware Tools configuration, with `vmware-toolbox-cmd config set appinfo disabled true` (`VMwareToolboxCmd.exe` on Windows), or with your configuration management tool, which can write `tools.conf` for many guests at once:

```ini
[appinfo]
disabled = true
```

Restart the VMware Tools service for the change to take effect.

>Note: This recommendation cannot be fully checked through the vSphere API, so the test asks for a manual review. The setting lives in the guest operating system's VMware Tools configuration (tools.conf), which vCenter Server cannot read. Check it in each guest with `vmware-toolbox-cmd` (or `VMwareToolboxCmd.exe`), or through your guest configuration management.

#### Related links

* [https://github.com/vmware/open-vm-tools/blob/master/open-vm-tools/tools.conf](https://github.com/vmware/open-vm-tools/blob/master/open-vm-tools/tools.conf)
* [MITRE ATT&CK T1518: Software Discovery](https://attack.mitre.org/techniques/T1518/)
* [MITRE ATT&CK T1082: System Information Discovery](https://attack.mitre.org/techniques/T1082/)
* [CIS VMware ESXi 9.0 Benchmark v1.0.0 - Page 291](https://www.cisecurity.org/benchmark/vmware)

<!--- Results --->
%TestResult%
