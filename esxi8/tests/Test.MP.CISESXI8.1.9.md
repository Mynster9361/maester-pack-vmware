1.9 (L2) Host hardware must enable AMD SEV-ES, if available

AMD SEV-ES (Secure Encrypted Virtualization with Encrypted State) encrypts a VM's memory and CPU registers with keys the hypervisor cannot read. It must be enabled in the server firmware before a VM can use it.

#### Rationale

SEV-ES protects the data of sensitive workloads from someone who controls the hypervisor or reads the host's memory.

#### Impact

A VM that uses SEV-ES gives up some features, such as vMotion and snapshots, and its guest operating system must support it. Enabling it in the firmware alone changes nothing for VMs that don't use it.

#### Audit procedure

For each AMD EPYC host, check in the firmware setup or the management controller that SEV-ES is enabled. Hosts with other processors don't apply.

#### Remediation action

Put the host in maintenance mode, reboot into the firmware setup, enable SEV-ES (often under memory encryption) and set the number of encrypted guests, save and reboot.

>Note: SEV-ES is a firmware setting that the vSphere API does not report. This test passes hosts that do not have AMD processors and asks for a review of AMD hosts.

#### Related links

* [https://docs.vmware.com/en/VMware-vSphere/8.0/vsphere-security/GUID-FB511CBA-4B89-469F-9799-D1347E1F2B0A.html?hWord=N4IghgNiBcIM4FMBuBaBcQF8g](https://docs.vmware.com/en/VMware-vSphere/8.0/vsphere-security/GUID-FB511CBA-4B89-469F-9799-D1347E1F2B0A.html?hWord=N4IghgNiBcIM4FMBuBaBcQF8g)
* [https://knowledge.broadcom.com/external/article/323299/enabling-evc-on-a-host-with-an-evc-suppo.html](https://knowledge.broadcom.com/external/article/323299/enabling-evc-on-a-host-with-an-evc-suppo.html)
* [MITRE ATT&CK T1003: OS Credential Dumping](https://attack.mitre.org/techniques/T1003/)
* [MITRE ATT&CK T1005: Data from Local System](https://attack.mitre.org/techniques/T1005/)
* [CIS VMware ESXi 8.0 Benchmark v1.4.0 - Page 36](https://www.cisecurity.org/benchmark/vmware)

<!--- Results --->
%TestResult%
