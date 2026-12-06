2.7 (L1) Host must have time synchronization services enabled and running

The NTP daemon (`ntpd`) keeps the host's clock in step with its time servers. Configuring servers is not enough: the service must run, and start with the host.

#### Rationale

When the service is stopped, the clock drifts, with the same consequences as having no time source at all.

#### Impact

None expected.

#### Remediation action

```powershell
Get-VMHost | Get-VMHostService | Where-Object Key -eq 'ntpd' | Set-VMHostService -Policy On -Confirm:$false
Get-VMHost | Get-VMHostService | Where-Object Key -eq 'ntpd' | Start-VMHostService -Confirm:$false
```

>Note: This test reads the NTP daemon service (`ntpd`) on every ESXi host in scope and passes when it is running and its startup policy is *Start and stop with host*.

#### Related links

* [https://developer.broadcom.com/xapis/esxcli-command-reference/latest/namespace/esxcli_system.html](https://developer.broadcom.com/xapis/esxcli-command-reference/latest/namespace/esxcli_system.html)
* [https://developer.broadcom.com/tools/esxcli/latest/](https://developer.broadcom.com/tools/esxcli/latest/)
* [CIS VMware ESXi 8.0 Benchmark v1.4.0 - Page 59](https://www.cisecurity.org/benchmark/vmware)

<!--- Results --->
%TestResult%
