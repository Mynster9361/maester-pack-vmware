1.2 (L1) Host hardware must enable UEFI Secure Boot

UEFI Secure Boot makes the server's firmware check the signature of the boot loader before it runs it. ESXi then checks every module and VIB it loads, so the chain of trust starts in the firmware.

#### Rationale

Without Secure Boot, an attacker with access to the boot disk can replace the boot loader or kernel with a modified one that hides from ESXi. Secure Boot stops unsigned boot code from running.

#### Impact

Turning Secure Boot on for an installed host can stop it from booting when an unsigned VIB is installed. Check first with `/usr/lib/vmware/secureboot/bin/secureBoot.py -c` on the host.

#### Audit procedure

In the ESXi Shell or over SSH, run `/usr/lib/vmware/secureboot/bin/secureBoot.py -s`: it returns `Enabled` when the server booted ESXi with UEFI Secure Boot. Recommendation 2.3 checks that ESXi also requires it.

#### Remediation action

1. On the host, check that it can boot with Secure Boot: `/usr/lib/vmware/secureboot/bin/secureBoot.py -c`.
2. Put the host in maintenance mode and reboot it into the server's firmware setup.
3. Set the boot mode to UEFI and enable Secure Boot, save and reboot.

>Note: This recommendation cannot be fully checked through the vSphere API, so the test asks for a manual review. The UEFI Secure Boot state of the server firmware is read on the host with `/usr/lib/vmware/secureboot/bin/secureBoot.py -s`, which the vSphere API does not expose. The secure boot enforcement of ESXi itself is checked by recommendation 2.3.

#### Related links

* [https://techdocs.broadcom.com/us/en/vmware-cis/vsphere/vsphere/8-0/vsphere-security/securing-esxi-hosts/uefi-secure-boot-for-esxi-hosts.html?utm_source=chatgpt.com](https://techdocs.broadcom.com/us/en/vmware-cis/vsphere/vsphere/8-0/vsphere-security/securing-esxi-hosts/uefi-secure-boot-for-esxi-hosts.html?utm_source=chatgpt.com)
* [https://knowledge.broadcom.com/external/article/434297](https://knowledge.broadcom.com/external/article/434297)
* [https://knowledge.broadcom.com/external/article?articleNumber=393506](https://knowledge.broadcom.com/external/article?articleNumber=393506)
* [MITRE ATT&CK T1542.003: Bootkit](https://attack.mitre.org/techniques/T1542/003/)
* [MITRE ATT&CK T1014: Rootkit](https://attack.mitre.org/techniques/T1014/)
* [CIS VMware ESXi 9.0 Benchmark v1.0.0 - Page 20](https://www.cisecurity.org/benchmark/vmware)

<!--- Results --->
%TestResult%
