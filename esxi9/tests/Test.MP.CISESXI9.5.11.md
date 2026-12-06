5.11 (L1) Host must isolate management communications

The VMkernel interfaces that carry management traffic should be on a network of their own, apart from VM, storage and vMotion traffic.

#### Rationale

When management traffic shares a network with VMs or other services, more systems can reach the host's management services and its traffic.

#### Impact

Moving management traffic to its own network needs network changes and careful planning, so as not to lose the connection to the host.

#### Audit procedure

List the VMkernel interfaces of each host and the traffic they carry (below), and check that management traffic has its own interface on a network that only management systems can reach.

#### Remediation action

Put the management VMkernel interface on a dedicated VLAN or physical network that only administrators and management systems can reach, and enable only the traffic types each interface needs.

>Note: This recommendation cannot be fully checked through the vSphere API, so the test asks for a manual review. Check that management traffic uses only dedicated VMkernel interfaces on an isolated network. The VMkernel interfaces of each host and the traffic they carry are listed below.

#### Related links

* [MITRE ATT&CK T1599: Network Boundary Bridging](https://attack.mitre.org/techniques/T1599/)
* [MITRE ATT&CK T1040: Network Sniffing](https://attack.mitre.org/techniques/T1040/)
* [MITRE ATT&CK T1210: Exploitation of Remote Services](https://attack.mitre.org/techniques/T1210/)
* [CIS VMware ESXi 9.0 Benchmark v1.0.0 - Page 171](https://www.cisecurity.org/benchmark/vmware)

<!--- Results --->
%TestResult%
