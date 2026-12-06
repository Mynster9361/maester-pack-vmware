1.3 (L1) Host hardware must enable Intel TXT, if available

Intel Trusted Execution Technology (TXT) measures the boot of the platform with the help of the TPM, so ESXi and vCenter Server can attest that a host started in a known state.

#### Rationale

TXT gives a hardware root of trust for the boot process: a host whose firmware or boot code was changed no longer attests as trusted.

#### Impact

Some firmware updates or unclean shutdowns can trigger attestation alarms in vCenter Server until the host is restarted or the firmware is updated.

#### Remediation action

Put the host in maintenance mode, reboot into the firmware setup, enable the TPM and Intel TXT (sometimes called Trusted Execution or DRTM), save and reboot. Check again with `esxcli hardware trustedboot get`.

>Note: This test reads `esxcli hardware trustedboot get` on every ESXi host in scope. An Intel host with DRTM enabled passes, a host with another CPU vendor passes, and an Intel host without DRTM asks for a review, because the test cannot tell whether the server supports TXT.

#### Related links

* [MITRE ATT&CK T1542.001: System Firmware](https://attack.mitre.org/techniques/T1542/001/)
* [MITRE ATT&CK T1014: Rootkit](https://attack.mitre.org/techniques/T1014/)
* [CIS VMware ESXi 8.0 Benchmark v1.4.0 - Page 24](https://www.cisecurity.org/benchmark/vmware)

<!--- Results --->
%TestResult%
