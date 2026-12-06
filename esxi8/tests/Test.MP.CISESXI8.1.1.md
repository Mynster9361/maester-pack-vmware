1.1 (L1) Host hardware must have auditable, authentic, and up to date system & device firmware

The firmware of the server and its components (BIOS/UEFI, management controller, network and storage adapters, disks, TPM) runs below ESXi and is trusted by it. Firmware is patched like any other software, and it should come from the hardware vendor.

#### Rationale

Old firmware has known vulnerabilities that ESXi cannot protect against, and an attacker who changes firmware can survive a reinstall of the hypervisor. Firmware the vendor signed and still supports is the baseline for a trustworthy host.

#### Impact

Firmware updates usually need a maintenance window and a reboot. Update firmware together with the ESXi drivers the VMware Compatibility Guide pairs with it.

#### Audit procedure

List the firmware versions of every host (the vendor's management controller or a vSphere Lifecycle Manager hardware support manager shows them all) and compare them with the versions your hardware vendor currently supports for your ESXi release. The table below shows each host's model and BIOS version as a starting point.

#### Remediation action

1. Check each server model in the VMware Compatibility Guide for the firmware and driver versions supported with your ESXi release.
2. Download firmware only from the hardware vendor, and prefer the vendor's update tooling (for example a vSphere Lifecycle Manager hardware support manager, iDRAC, iLO or XClarity).
3. Put the host in maintenance mode, apply the update, reboot, and check the versions again.

>Note: This recommendation cannot be fully checked through the vSphere API, so the test asks for a manual review. Firmware versions of the BIOS/UEFI, BMC, NICs, HBAs and other devices are not reported by the vSphere API. The hardware model and BIOS version of each host are listed below.

#### Related links

* [MITRE ATT&CK T1542.001: System Firmware](https://attack.mitre.org/techniques/T1542/001/)
* [MITRE ATT&CK T1495: Firmware Corruption](https://attack.mitre.org/techniques/T1495/)
* [CIS VMware ESXi 8.0 Benchmark v1.4.0 - Page 19](https://www.cisecurity.org/benchmark/vmware)

<!--- Results --->
%TestResult%
