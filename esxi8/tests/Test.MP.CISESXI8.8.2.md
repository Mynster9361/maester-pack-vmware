8.2 (L1) VMware Tools must have all software updates installed

Broadcom publishes VMware Tools updates that fix security vulnerabilities.

#### Rationale

Keeping Tools current closes vulnerabilities in a component that runs with high privileges in every guest.

#### Impact

Upgrading Tools can need a guest restart.

#### Remediation action

Upgrade VMware Tools, with `Get-VM <vm> | Update-Tools -NoReboot`, the vSphere Client, or the guest's package manager for open-vm-tools.

>Note: This test reads the VMware Tools version status that vCenter Server reports for every virtual machine in scope and passes when it is current. Guests that manage their own tools (open-vm-tools) or have none running need a review.

#### Related links

* [https://knowledge.broadcom.com/external/article/392913](https://knowledge.broadcom.com/external/article/392913)
* [https://knowledge.broadcom.com/external/article/415766](https://knowledge.broadcom.com/external/article/415766)
* [MITRE ATT&CK T1210: Exploitation of Remote Services](https://attack.mitre.org/techniques/T1210/)
* [MITRE ATT&CK T1068: Exploitation for Privilege Escalation](https://attack.mitre.org/techniques/T1068/)
* [MITRE ATT&CK T1611: Escape to Host](https://attack.mitre.org/techniques/T1611/)
* [CIS VMware ESXi 8.0 Benchmark v1.4.0 - Page 279](https://www.cisecurity.org/benchmark/vmware)

<!--- Results --->
%TestResult%
