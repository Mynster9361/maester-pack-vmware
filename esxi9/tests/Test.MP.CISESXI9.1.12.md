1.12 (L2) Host integrated hardware management controller must deactivate internal networking

Some servers give the management controller a network connection into ESXi over an internal USB network interface (vusb0). `Net.BMCNetworkEnable` turns that connection on or off.

#### Rationale

The internal network connects the management controller and the hypervisor directly, outside the firewalls between their networks. Turning it off removes that path.

#### Impact

Vendor tools that use the internal connection (for example to collect inventory from the host) stop working through it.

#### Remediation action

```powershell
Get-VMHost | Get-AdvancedSetting -Name 'Net.BMCNetworkEnable' | Set-AdvancedSetting -Value 0 -Confirm:$false
```

In the vSphere Client: select the host > **Configure** > **System** > **Advanced System Settings** > **Edit**, filter for `Net.BMCNetworkEnable` and set it to `0`.

>Note: This test reads the advanced setting `Net.BMCNetworkEnable` on every ESXi host in scope and passes when it is 0.

#### Related links

* [MITRE ATT&CK T1599: Network Boundary Bridging](https://attack.mitre.org/techniques/T1599/)
* [MITRE ATT&CK T1133: External Remote Services](https://attack.mitre.org/techniques/T1133/)
* [CIS VMware ESXi 9.0 Benchmark v1.0.0 - Page 40](https://www.cisecurity.org/benchmark/vmware)

<!--- Results --->
%TestResult%
