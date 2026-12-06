8.1 (L1) VMware Tools must be a version that has not reached End of General Support status

VMware Tools releases have an end of general support date, like ESXi. vCenter Server reports a VM's Tools version as current, supported, too old or blocked.

#### Rationale

Tools runs with high privileges in the guest. A version out of support collects vulnerabilities that will not be fixed.

#### Impact

Upgrading Tools can need a guest restart.

#### Remediation action

Upgrade VMware Tools, with `Get-VM <vm> | Update-Tools -NoReboot`, the vSphere Client, or the guest's package manager for open-vm-tools.

>Note: This test reads the VMware Tools version status that vCenter Server reports for every virtual machine in scope. It fails versions reported as too old or blocklisted, and asks for a review of guests that manage their own tools (open-vm-tools) or have none running.

#### Related links

* [https://knowledge.broadcom.com/external/article/415766](https://knowledge.broadcom.com/external/article/415766)
* [https://knowledge.broadcom.com/external/article/392913](https://knowledge.broadcom.com/external/article/392913)
* [MITRE ATT&CK T1210: Exploitation of Remote Services](https://attack.mitre.org/techniques/T1210/)
* [MITRE ATT&CK T1068: Exploitation for Privilege Escalation](https://attack.mitre.org/techniques/T1068/)
* [MITRE ATT&CK T1611: Escape to Host](https://attack.mitre.org/techniques/T1611/)
* [CIS VMware ESXi 9.0 Benchmark v1.0.0 - Page 276](https://www.cisecurity.org/benchmark/vmware)

<!--- Results --->
%TestResult%
