3.24 (L1) Host must display a login banner for the DCUI and Host Client

`Annotations.WelcomeMessage` sets the text the host's console (DCUI) and the Host Client sign-in page show.

#### Rationale

A login banner states who may use the system and that use is monitored, which many organisations need for legal reasons.

#### Impact

None.

#### Remediation action

```powershell
Get-VMHost | Get-AdvancedSetting -Name 'Annotations.WelcomeMessage' |
    Set-AdvancedSetting -Value 'Authorized use only. Activity may be monitored.' -Confirm:$false
```

Use the text your organisation has approved.

>Note: This test reads `Annotations.WelcomeMessage` on every ESXi host in scope and passes when a banner is set. Check that the text is your approved banner.

#### Related links

* [CIS VMware ESXi 9.0 Benchmark v1.0.0 - Page 118](https://www.cisecurity.org/benchmark/vmware)

<!--- Results --->
%TestResult%
