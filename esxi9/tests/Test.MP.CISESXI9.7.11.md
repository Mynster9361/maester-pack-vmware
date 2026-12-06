7.11 (L1) Virtual machines must remove unnecessary AHCI devices

A SATA (AHCI) controller is a virtual device for disks and CD/DVD drives. Many VMs have one only for a CD/DVD drive they don't use.

#### Rationale

An unused controller is attack surface without a purpose.

#### Impact

Don't remove a controller that a disk or CD/DVD drive you need is attached to.

#### Remediation action

Power off the VM, move or remove the devices on the controller, then remove it in the vSphere Client: VM > **Edit Settings** > **SATA controller** > **Remove**.

>Note: This test lists the virtual hardware of every virtual machine in scope and asks for a review of each VM that has a SATA (AHCI) controller, which may back a required disk or CD/DVD drive.

#### Related links

* [https://knowledge.broadcom.com/external/article?legacyId=2007240](https://knowledge.broadcom.com/external/article?legacyId=2007240)
* [https://knowledge.broadcom.com/external/article/315390](https://knowledge.broadcom.com/external/article/315390)
* [MITRE ATT&CK T1611: Escape to Host](https://attack.mitre.org/techniques/T1611/)
* [CIS VMware ESXi 9.0 Benchmark v1.0.0 - Page 235](https://www.cisecurity.org/benchmark/vmware)

<!--- Results --->
%TestResult%
