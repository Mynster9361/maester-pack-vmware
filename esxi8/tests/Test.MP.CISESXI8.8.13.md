8.13 (L1) VMware Tools must enable VMware Tools logging

VMware Tools can log its own activity in the guest. `[logging] log` turns that on.

#### Rationale

Tools runs with high privileges and can be used from the host. Its log shows what it did.

#### Impact

The log uses a little disk space in the guest.

#### Audit procedure

In each guest operating system, run `vmware-toolbox-cmd config get logging log` (`VMwareToolboxCmd.exe` on Windows) and check that it returns `true`. A key that is not set uses the VMware Tools default.

#### Remediation action

Set it in each guest's VMware Tools configuration, with `vmware-toolbox-cmd config set logging log true` (`VMwareToolboxCmd.exe` on Windows), or with your configuration management tool, which can write `tools.conf` for many guests at once:

```ini
[logging]
log = true
```

Restart the VMware Tools service for the change to take effect.

>Note: This recommendation cannot be fully checked through the vSphere API, so the test asks for a manual review. The setting lives in the guest operating system's VMware Tools configuration (tools.conf), which vCenter Server cannot read. Check it in each guest with `vmware-toolbox-cmd` (or `VMwareToolboxCmd.exe`), or through your guest configuration management.

#### Related links

* [MITRE ATT&CK T1685: Disable or Modify Tools](https://attack.mitre.org/techniques/T1685/)
* [MITRE ATT&CK T1070: Indicator Removal](https://attack.mitre.org/techniques/T1070/)
* [CIS VMware ESXi 8.0 Benchmark v1.4.0 - Page 301](https://www.cisecurity.org/benchmark/vmware)

<!--- Results --->
%TestResult%
