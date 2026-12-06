3.3 (L1) Host must deactivate the ESXi Managed Object Browser (MOB)

The Managed Object Browser (MOB) is a web page on the host for browsing and calling the vSphere API, meant for developers.

#### Rationale

The MOB lets anyone with credentials read and change the host's configuration through a browser, outside the normal tools and their safeguards.

#### Impact

Developers who use the MOB to explore the API need to use another tool, or turn it on for a while on a test host.

#### Remediation action

```powershell
Get-VMHost | Get-AdvancedSetting -Name 'Config.HostAgent.plugins.solo.enableMob' | Set-AdvancedSetting -Value $false -Confirm:$false
```

In the vSphere Client: select the host > **Configure** > **System** > **Advanced System Settings** > **Edit**, filter for `Config.HostAgent.plugins.solo.enableMob` and set it to `false`.

>Note: This test reads the advanced setting `Config.HostAgent.plugins.solo.enableMob` on every ESXi host in scope and passes when it is false.

#### Related links

* [https://docs.vmware.com/en/VMware-vSphere/8.0/vsphere-security/GUID-0EF83EA7-277C-400B-B697-04BDC9173EA3.html](https://docs.vmware.com/en/VMware-vSphere/8.0/vsphere-security/GUID-0EF83EA7-277C-400B-B697-04BDC9173EA3.html)
* [MITRE ATT&CK T1190: Exploit Public-Facing Application](https://attack.mitre.org/techniques/T1190/)
* [MITRE ATT&CK T1082: System Information Discovery](https://attack.mitre.org/techniques/T1082/)
* [CIS VMware ESXi 8.0 Benchmark v1.4.0 - Page 76](https://www.cisecurity.org/benchmark/vmware)

<!--- Results --->
%TestResult%
