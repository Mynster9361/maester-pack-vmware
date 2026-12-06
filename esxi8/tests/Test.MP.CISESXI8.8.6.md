8.6 (L1) VMware Tools must limit the automatic removal of features

When VMware Tools upgrades, it can remove features from the guest. `[autoupgrade] allow-remove-feature` in tools.conf controls that.

#### Rationale

A feature removed without notice can turn off a control you rely on, such as logging.

#### Impact

Features are removed only when you choose.

#### Audit procedure

In each guest operating system, run `vmware-toolbox-cmd config get autoupgrade allow-remove-feature` (`VMwareToolboxCmd.exe` on Windows) and check that it returns `false`. A key that is not set uses the VMware Tools default.

#### Remediation action

Set it in each guest's VMware Tools configuration, with `vmware-toolbox-cmd config set autoupgrade allow-remove-feature false` (`VMwareToolboxCmd.exe` on Windows), or with your configuration management tool, which can write `tools.conf` for many guests at once:

```ini
[autoupgrade]
allow-remove-feature = false
```

Restart the VMware Tools service for the change to take effect.

>Note: This recommendation cannot be fully checked through the vSphere API, so the test asks for a manual review. The setting lives in the guest operating system's VMware Tools configuration (tools.conf), which vCenter Server cannot read. Check it in each guest with `vmware-toolbox-cmd` (or `VMwareToolboxCmd.exe`), or through your guest configuration management.

#### Related links

* [https://github.com/vmware/open-vm-tools/blob/master/open-vm-tools/tools.conf](https://github.com/vmware/open-vm-tools/blob/master/open-vm-tools/tools.conf)
* [MITRE ATT&CK T1685: Disable or Modify Tools](https://attack.mitre.org/techniques/T1685/)
* [CIS VMware ESXi 8.0 Benchmark v1.4.0 - Page 287](https://www.cisecurity.org/benchmark/vmware)

<!--- Results --->
%TestResult%
