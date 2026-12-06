6.4.1 (L1) Host SNMP services, if enabled, must limit access

When SNMP is enabled on the host, its configuration decides who can read data from it and where it sends traps.

#### Rationale

SNMP v1 and v2c send community strings in clear text. SNMPv3 with authentication and encryption, and a firewall limited to the monitoring systems, keep it from being misused.

#### Impact

Monitoring systems must use SNMPv3 credentials.

#### Audit procedure

On each host with SNMP enabled, run `esxcli system snmp get` and check that only SNMPv3 users are set up, no v1/v2c communities, and that the snmp firewall ruleset allows only your monitoring systems.

#### Remediation action

Use SNMPv3 with authentication and privacy (`esxcli system snmp set --authentication SHA1 --privacy AES128` and a user), limit the SNMP firewall ruleset to your monitoring systems, and remove v1/v2c communities. Or turn SNMP off (recommendation 3.6).

>Note: This test reads `esxcli system snmp get` on every ESXi host in scope. It passes a host where SNMP is disabled and asks for a review of the SNMP configuration where it is enabled.

#### Related links

* [https://docs.vmware.com/en/VMware-vSphere/8.0/vsphere-monitoring-performance/GUID-8EF36D7D-59B6-4C74-B1AA-4A9D18AB6250.html](https://docs.vmware.com/en/VMware-vSphere/8.0/vsphere-monitoring-performance/GUID-8EF36D7D-59B6-4C74-B1AA-4A9D18AB6250.html)
* [MITRE ATT&CK T1602.001: SNMP (MIB Dump)](https://attack.mitre.org/techniques/T1602/001/)
* [CIS VMware ESXi 9.0 Benchmark v1.0.0 - Page 189](https://www.cisecurity.org/benchmark/vmware)

<!--- Results --->
%TestResult%
