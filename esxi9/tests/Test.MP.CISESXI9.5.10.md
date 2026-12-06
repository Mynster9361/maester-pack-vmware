5.10 (L1) Host must restrict the use of Virtual Guest Tagging (VGT) on standard virtual switches

VLAN 4095 on a standard port group turns on Virtual Guest Tagging: the VMs receive tagged traffic of all VLANs and choose their own.

#### Rationale

A VM with VGT can reach every VLAN on the uplink, not only the one it should be on.

#### Impact

VMs that really need several VLANs, such as virtual routers or firewalls, need VGT; exclude their hosts with `CISESXI9.HostFilter`.

#### Remediation action

```powershell
Get-VirtualPortGroup -Standard | Where-Object VLanId -eq 4095 | Set-VirtualPortGroup -VLanId <vlan>
```

>Note: This test reads the VLAN ID of every standard port group on every ESXi host in scope and fails any that uses VLAN 4095 (Virtual Guest Tagging). Exclude a host that needs VGT with the `CISESXI9.HostFilter` setting.

#### Related links

* [http://www.cisco.com/c/en/us/td/docs/switches/lan/catalyst4500/12-2/20ew/configuration/guide/config/vlans.html#wp1038758](http://www.cisco.com/c/en/us/td/docs/switches/lan/catalyst4500/12-2/20ew/configuration/guide/config/vlans.html#wp1038758)
* [MITRE ATT&CK T1599: Network Boundary Bridging](https://attack.mitre.org/techniques/T1599/)
* [CIS VMware ESXi 9.0 Benchmark v1.0.0 - Page 169](https://www.cisecurity.org/benchmark/vmware)

<!--- Results --->
%TestResult%
