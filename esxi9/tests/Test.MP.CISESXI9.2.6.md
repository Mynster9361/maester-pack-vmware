2.6 (L1) Host must have reliable time synchronization sources

ESXi takes its time from NTP (or PTP) servers. The clock is used for logs, certificates, authentication and the timestamps of VM events.

#### Rationale

Logs with a wrong or drifting clock cannot be matched with other systems during an investigation, and certificate and token checks can fail.

#### Impact

None expected. The host needs to reach the time servers, and the NTP client firewall rule must be enabled.

#### Remediation action

```powershell
Get-VMHost | Add-VMHostNtpServer -NtpServer 'ntp1.contoso.local', 'ntp2.contoso.local'
Get-VMHost | Get-VMHostFirewallException | Where-Object Name -eq 'NTP Client' | Set-VMHostFirewallException -Enabled $true
```

Or in the vSphere Client: host > **Configure** > **System** > **Time Configuration** > **Edit**. List the servers in `CISESXI9.NtpServers` to check that only those are used.

>Note: This test reads the NTP servers of every ESXi host in scope. It passes when at least one is configured and, when the `CISESXI9.NtpServers` setting lists the approved servers, when every configured server is one of them.

#### Related links

* [https://docs.vmware.com/en/VMware-vSphere/8.0/vsphere-security/GUID-2553C86E-7981-4F79-B9FC-A6CECA52F6CC.html](https://docs.vmware.com/en/VMware-vSphere/8.0/vsphere-security/GUID-2553C86E-7981-4F79-B9FC-A6CECA52F6CC.html)
* [CIS VMware ESXi 9.0 Benchmark v1.0.0 - Page 54](https://www.cisecurity.org/benchmark/vmware)

<!--- Results --->
%TestResult%
