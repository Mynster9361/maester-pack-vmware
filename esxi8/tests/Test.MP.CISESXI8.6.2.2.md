6.2.2 (L1) Host must ensure all datastores have unique names

Datastores have a name in vCenter Server and on each host. Default names such as datastore1 repeat on every new host.

#### Rationale

Unclear or duplicate names lead to mistakes, such as placing a VM or its backup on the wrong storage, or deleting the wrong datastore.

#### Impact

Scripts, backup jobs and monitoring that use a datastore's name need the new name.

#### Remediation action

```powershell
Get-Datastore -Name 'datastore1' | Set-Datastore -Name 'esx01-local'
```

Use a naming convention that tells the datastores apart.

>Note: This test lists the datastores of the ESXi hosts in scope and fails duplicate names and default names such as `datastore1` or `datastore1 (1)`.

#### Related links

* [CIS VMware ESXi 8.0 Benchmark v1.4.0 - Page 179](https://www.cisecurity.org/benchmark/vmware)

<!--- Results --->
%TestResult%
