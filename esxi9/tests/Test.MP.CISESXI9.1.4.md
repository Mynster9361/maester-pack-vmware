1.4 (L1) Host hardware must enable and configure a TPM 2.0

A TPM 2.0 chip stores keys and boot measurements in hardware. ESXi uses it to seal the host's configuration encryption keys and to report the boot measurements to vCenter Server.

#### Rationale

Without a TPM, the keys that protect the host's configuration are stored with the configuration itself, and vCenter Server cannot attest how the host booted.

#### Impact

Enabling the TPM after installation needs a reboot. Back up the host's recovery key (`esxcli system settings encryption recovery list`) once the TPM is in use.

#### Remediation action

Put the host in maintenance mode, reboot into the firmware setup, enable the TPM in TPM 2.0 mode (with the hash algorithm SHA-256 where the setup offers a choice), save and reboot. Check again with `esxcli hardware trustedboot get`.

>Note: This test reads `esxcli hardware trustedboot get` on every ESXi host in scope and passes when a TPM is present. Check in the firmware that the TPM runs in 2.0 mode.

#### Related links

* [https://knowledge.broadcom.com/external/article?articleNumber=393506](https://knowledge.broadcom.com/external/article?articleNumber=393506)
* [https://developer.broadcom.com/xapis/esxcli-command-reference/latest/namespace/esxcli_system.html](https://developer.broadcom.com/xapis/esxcli-command-reference/latest/namespace/esxcli_system.html)
* [https://developer.broadcom.com/tools/esxcli/latest/](https://developer.broadcom.com/tools/esxcli/latest/)
* [MITRE ATT&CK T1542.001: System Firmware](https://attack.mitre.org/techniques/T1542/001/)
* [MITRE ATT&CK T1553.006: Code Signing Policy Modification](https://attack.mitre.org/techniques/T1553/006/)
* [CIS VMware ESXi 9.0 Benchmark v1.0.0 - Page 24](https://www.cisecurity.org/benchmark/vmware)

<!--- Results --->
%TestResult%
