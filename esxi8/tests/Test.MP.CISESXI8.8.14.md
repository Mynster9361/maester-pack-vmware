8.14 (L1) VMware Tools must send VMware Tools logs to the system log service

VMware Tools can send its log to the guest's system log instead of a file of its own, for example with `[logging] vmsvc.handler = syslog` on Linux.

#### Rationale

In the system log, Tools' messages reach your central log collection with the guest's other logs.

#### Impact

None expected.

#### Audit procedure

In each guest operating system, run `vmware-toolbox-cmd config get logging vmsvc.handler` (`VMwareToolboxCmd.exe` on Windows) and check that it returns `syslog`. A key that is not set uses the VMware Tools default.

#### Remediation action

Set it in each guest's VMware Tools configuration, with `vmware-toolbox-cmd config set logging vmsvc.handler syslog` (`VMwareToolboxCmd.exe` on Windows), or with your configuration management tool, which can write `tools.conf` for many guests at once:

```ini
[logging]
vmsvc.handler = syslog
```

Restart the VMware Tools service for the change to take effect.

>Note: This recommendation cannot be fully checked through the vSphere API, so the test asks for a manual review. The setting lives in the guest operating system's VMware Tools configuration (tools.conf), which vCenter Server cannot read. Check it in each guest with `vmware-toolbox-cmd` (or `VMwareToolboxCmd.exe`), or through your guest configuration management.

#### Related links

* [https://github.com/vmware/open-vm-tools/blob/master/open-vm-tools/tools.conf](https://github.com/vmware/open-vm-tools/blob/master/open-vm-tools/tools.conf)
* [MITRE ATT&CK T1685: Disable or Modify Tools](https://attack.mitre.org/techniques/T1685/)
* [MITRE ATT&CK T1070: Indicator Removal](https://attack.mitre.org/techniques/T1070/)
* [CIS VMware ESXi 8.0 Benchmark v1.4.0 - Page 302](https://www.cisecurity.org/benchmark/vmware)

<!--- Results --->
%TestResult%
