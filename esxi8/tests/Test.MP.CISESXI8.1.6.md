1.6 (L1) Host integrated hardware management controller must enable time synchronization

The management controller keeps its own clock, which it uses for its logs, certificates and sessions.

#### Rationale

Logs with the wrong time cannot be matched with the host's and other systems' logs during an investigation, and a wrong clock can make certificate checks fail.

#### Impact

None expected. The controller needs to reach the NTP servers on the network.

#### Audit procedure

Sign in to the server's management controller (iDRAC, iLO, XClarity, CIMC or similar) or use the vendor's management tooling, and check the settings below for every host. `esxcli hardware ipmi bmc get` on the host shows the controller's address.

- NTP (or another approved time source) is enabled.
- It uses your organisation's time servers.
- Its clock agrees with the host's.

#### Remediation action

In the management controller's network or date and time settings, enable NTP and enter your organisation's NTP servers.

>Note: This recommendation cannot be fully checked through the vSphere API, so the test asks for a manual review. Time synchronization of the integrated management controller is configured in the controller, which vCenter Server cannot read. Host time synchronization is checked by recommendations 2.6 and 2.7.

#### Related links

* [https://knowledge.broadcom.com/external/article/317537/configuring-network-time-protocol-ntp-on.html](https://knowledge.broadcom.com/external/article/317537/configuring-network-time-protocol-ntp-on.html)
* [CIS VMware ESXi 8.0 Benchmark v1.4.0 - Page 30](https://www.cisecurity.org/benchmark/vmware)

<!--- Results --->
%TestResult%
