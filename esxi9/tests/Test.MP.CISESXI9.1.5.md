1.5 (L1) Host integrated hardware management controller must be secure

The server's integrated management controller (iDRAC, iLO, XClarity, CIMC and others) gives full control of the hardware: power, console, virtual media and firmware. It runs its own operating system and network services.

#### Rationale

Anyone who controls the management controller controls the host, whatever the ESXi settings say. Its unused services, default accounts and open network access are a direct way in.

#### Impact

Turning off a management feature or access method can break monitoring or tooling that uses it. Check what uses the controller before changing it.

#### Audit procedure

Sign in to the server's management controller (iDRAC, iLO, XClarity, CIMC or similar) or use the vendor's management tooling, and check the settings below for every host. `esxcli hardware ipmi bmc get` on the host shows the controller's address.

- Firmware is current and supported by the vendor.
- Unused services and access methods are disabled.
- No default accounts or passwords are in use.
- It is reachable only from the management network or administrators' workstations.
- Web and API access use TLS.

#### Remediation action

Following the vendor's hardening guide: update its firmware, disable the services and access methods you don't use (for example IPMI over LAN, SSH, Redfish or virtual media), change default passwords, restrict access to a management network, and turn on its event logging.

>Note: This recommendation cannot be fully checked through the vSphere API, so the test asks for a manual review. The configuration of the integrated management controller (iDRAC, iLO, XClarity, CIMC, ...) is not visible to vCenter Server. Review it in the controller or with the vendor's management tools.

#### Related links

* [https://knowledge.broadcom.com/external/article/424026/security-hardening-for-esxi-and-vcenter.html?utm_source=chatgpt.com](https://knowledge.broadcom.com/external/article/424026/security-hardening-for-esxi-and-vcenter.html?utm_source=chatgpt.com)
* [MITRE ATT&CK T1078.001: Default Accounts](https://attack.mitre.org/techniques/T1078/001/)
* [MITRE ATT&CK T1133: External Remote Services](https://attack.mitre.org/techniques/T1133/)
* [MITRE ATT&CK T1495: Firmware Corruption](https://attack.mitre.org/techniques/T1495/)
* [CIS VMware ESXi 9.0 Benchmark v1.0.0 - Page 26](https://www.cisecurity.org/benchmark/vmware)

<!--- Results --->
%TestResult%
