1.7 (L1) Host integrated hardware management controller must enable remote logging of events

The management controller records hardware events and every sign-in and change made through it, in its own log.

#### Rationale

Changes made through the management controller don't appear in ESXi's logs. Sending its log to your central log collector keeps a record that an attacker who takes over the controller cannot erase.

#### Impact

None expected. The controller needs network access to the log collector.

#### Audit procedure

Sign in to the server's management controller (iDRAC, iLO, XClarity, CIMC or similar) or use the vendor's management tooling, and check the settings below for every host. `esxcli hardware ipmi bmc get` on the host shows the controller's address.

- Remote logging (syslog or the vendor's equivalent) is enabled.
- It sends security, authentication and hardware events to your central log collector.

#### Remediation action

In the management controller's logging or alerting settings, enable remote syslog and enter your central log collector. Use TLS where the controller supports it.

>Note: This recommendation cannot be fully checked through the vSphere API, so the test asks for a manual review. Remote logging of the integrated management controller is configured in the controller, which vCenter Server cannot read.

#### Related links

* [MITRE ATT&CK T1070: Indicator Removal](https://attack.mitre.org/techniques/T1070/)
* [CIS VMware ESXi 8.0 Benchmark v1.4.0 - Page 32](https://www.cisecurity.org/benchmark/vmware)

<!--- Results --->
%TestResult%
