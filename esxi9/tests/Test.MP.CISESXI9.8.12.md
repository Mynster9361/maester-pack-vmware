8.12 (L1) VMware Tools must limit the use of MSI transforms when reconfiguring VMware Tools

On Windows, VMware Tools upgrades can apply MSI transforms that change how Tools is installed. `[autoupgrade] allow-msi-transforms` controls that.

#### Rationale

A transform can change what the installer does, with full rights in the guest.

#### Impact

Only Windows guests. Upgrades use the standard installation.

#### Audit procedure

In each guest operating system, run `vmware-toolbox-cmd config get autoupgrade allow-msi-transforms` (`VMwareToolboxCmd.exe` on Windows) and check that it returns `false`. A key that is not set uses the VMware Tools default.

#### Remediation action

Set it in each guest's VMware Tools configuration, with `vmware-toolbox-cmd config set autoupgrade allow-msi-transforms false` (`VMwareToolboxCmd.exe` on Windows), or with your configuration management tool, which can write `tools.conf` for many guests at once:

```ini
[autoupgrade]
allow-msi-transforms = false
```

Restart the VMware Tools service for the change to take effect.

>Note: This recommendation cannot be fully checked through the vSphere API, so the test asks for a manual review. The setting lives in the guest operating system's VMware Tools configuration (tools.conf), which vCenter Server cannot read. Check it in each guest with `vmware-toolbox-cmd` (or `VMwareToolboxCmd.exe`), or through your guest configuration management.

#### Related links

* [MITRE ATT&CK T1675: ESXi Administration Command](https://attack.mitre.org/techniques/T1675/)
* [CIS VMware ESXi 9.0 Benchmark v1.0.0 - Page 297](https://www.cisecurity.org/benchmark/vmware)

<!--- Results --->
%TestResult%
