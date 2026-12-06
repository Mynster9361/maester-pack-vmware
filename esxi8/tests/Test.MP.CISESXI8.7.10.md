7.10 (L1) Virtual machines must remove unnecessary audio devices

A sound card is a virtual device that server VMs rarely need.

#### Rationale

Every virtual device is more code between the guest and the hypervisor that can have vulnerabilities.

#### Impact

Workloads that play or record sound lose it.

#### Remediation action

Power off the VM and remove the sound card in the vSphere Client: VM > **Edit Settings** > **Sound card** > **Remove**.

>Note: This test lists the virtual hardware of every virtual machine in scope and fails each VM that has a sound card. Remove the device, or exclude a VM that needs it with the `CISESXI8.VmFilter` setting.

#### Related links

* [https://knowledge.broadcom.com/external/article?legacyId=2007240](https://knowledge.broadcom.com/external/article?legacyId=2007240)
* [https://knowledge.broadcom.com/external/article/315390](https://knowledge.broadcom.com/external/article/315390)
* [MITRE ATT&CK T1123: Audio Capture](https://attack.mitre.org/techniques/T1123/)
* [MITRE ATT&CK T1611: Escape to Host](https://attack.mitre.org/techniques/T1611/)
* [CIS VMware ESXi 8.0 Benchmark v1.4.0 - Page 235](https://www.cisecurity.org/benchmark/vmware)

<!--- Results --->
%TestResult%
