2.1 (L1) Host must run software that has not reached End of General Support status

Each ESXi release has a published end of general support date. After it, the release gets no more security updates.

#### Rationale

A host on a release that is out of support collects vulnerabilities that will never be fixed.

#### Impact

Upgrading to a supported release needs planning: hardware compatibility, vCenter Server version and a maintenance window for each host.

#### Audit procedure

Compare the version and build of each host (listed below) with the Broadcom product lifecycle matrix. A host passes when its release is still in general support.

#### Remediation action

Upgrade the host to a release that is in general support, with vSphere Lifecycle Manager (through vCenter Server) or `esxcli software profile update` on a standalone host. Check the Broadcom product lifecycle page for the dates.

>Note: This recommendation cannot be fully checked through the vSphere API, so the test asks for a manual review. Compare the version and build of each host, listed below, with the Broadcom product lifecycle matrix.

#### Related links

* [https://knowledge.broadcom.com/external/article/322186](https://knowledge.broadcom.com/external/article/322186)
* [https://knowledge.broadcom.com/external/article/308161](https://knowledge.broadcom.com/external/article/308161)
* [MITRE ATT&CK T1190: Exploit Public-Facing Application](https://attack.mitre.org/techniques/T1190/)
* [MITRE ATT&CK T1210: Exploitation of Remote Services](https://attack.mitre.org/techniques/T1210/)
* [MITRE ATT&CK T1068: Exploitation for Privilege Escalation](https://attack.mitre.org/techniques/T1068/)
* [CIS VMware ESXi 9.0 Benchmark v1.0.0 - Page 43](https://www.cisecurity.org/benchmark/vmware)

<!--- Results --->
%TestResult%
