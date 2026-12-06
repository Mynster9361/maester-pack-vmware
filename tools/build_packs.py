"""Builds the CIS VMware ESXi Maester packs from the benchmark index, the check catalogue and the guide text.

Usage (from the repository root):
    python tools/build_packs.py

Inputs:
    tools/data/cis-esxi8.index.json, cis-esxi9.index.json  each recommendation's number, title, level, profile,
                                                           page and reference links (tools/extract_cis.py)
    tools/checks.py                                        how each recommendation is tested
    tools/docs.py                                          the text of each test's guide, in our own words
    tools/templates/                                       the helpers and the connector

Everything under esxi8/ and esxi9/ is generated: change tools/ and run this again. The CI check fails when the
packs differ from what this script writes.
"""
import json
import os
import re
import shutil
import sys
import uuid

sys.path.insert(0, os.path.dirname(__file__))
from checks import AREA_DEFAULTS, ATTACK_NAMES, CHECKS, EXTENDED, FEATURE, MITRE, SECTIONS, SEVERITY, SEVERITY_GROUPS  # noqa: E402
from docs import DOCS  # noqa: E402

READ_ONLY = ('System.Anonymous', 'System.View', 'System.Read')

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
TOOLS = os.path.join(ROOT, 'tools')
OWNER = 'mynster9361'
REPO = 'maester-pack-vmware'
REPO_URL = f'https://github.com/{OWNER}/{REPO}'
AUTHOR = 'Mynster9361'
PACK_VERSION = '1.0.0'

PACKS = [
    # control: the framework key, used in each test's Control and as tests/frameworks/<key>.json.
    dict(folder='esxi8', code='CISESXI8', prefix='CisEsxi8', control='cis-vmware-esxi-8',
         data='cis-esxi8.index.json', esxi='8.0', benchmark='CIS VMware ESXi 8.0 Benchmark v1.4.0',
         framework_name='CIS VMware ESXi 8.0 Benchmark', framework_version='1.4.0'),
    dict(folder='esxi9', code='CISESXI9', prefix='CisEsxi9', control='cis-vmware-esxi-9',
         data='cis-esxi9.index.json', esxi='9.0', benchmark='CIS VMware ESXi 9.0 Benchmark v1.0.0',
         framework_name='CIS VMware ESXi 9.0 Benchmark', framework_version='1.0.0'),
]
CIS_URL = 'https://www.cisecurity.org/benchmark/vmware'

def ps_string(text):
    return "'" + text.replace("'", "''") + "'"


# ------------------------------------------------------------------------------------------- per test
def area_for(number, check):
    if check.get('area'):
        return check['area']
    for prefix, area in AREA_DEFAULTS:
        if number == prefix or number.startswith(prefix if prefix.endswith('.') else prefix + '.') or number == prefix:
            return area
    for prefix, area in AREA_DEFAULTS:
        if number.startswith(prefix):
            return area
    return 'configuration'


def feature_for(number):
    parts = number.split('.')
    return FEATURE.get('.'.join(parts[:2])) or FEATURE[parts[0]]


def substitute(text, pack):
    return text.replace('__P__', pack['prefix']).replace('__CODE__', pack['code']).replace('__NAME__', pack['benchmark'])


def function_name(pack, number):
    return f"Test-{pack['prefix']}R{number.replace('.', 'x')}"


def service_of(pack, number):
    """The service, Permission element and tags of a test. Every test uses the one connector; the tests that need
    more than read-only name the privilege and carry the tag Extended."""
    service = f"{pack['code']}.vSphere"
    need = EXTENDED.get(number)
    if not need:
        return service, f"{service}:Role:Read-only", []
    kind = 'Role' if need == 'Administrator' else 'Privilege'
    return service, f"{service}:{kind}:{need}", ['Extended']


def extended_note(pack, number):
    need = EXTENDED.get(number)
    if not need:
        return None
    if need == 'Administrator':
        why = ('it runs `esxcli system account list`, which ESXi allows only for an administrator')
    else:
        why = ('it reads data that ESXi gives only to a role with `Global.Settings` in addition to Read-only. '
               '`Global.Settings` also allows changing settings, so it is not part of the read-only role')
    return (f">Permission: this test needs more than the Read-only role, because {why}. With a read-only account it asks "
            f"for a manual review and names the privilege. It is tagged `Extended`: leave it out with "
            f"`Invoke-Maester -ExcludeTag Extended`.")


def render_ps1(pack, rec, check):
    number = rec['Number']
    rt = check.get('rt', 'Host')
    severity = SEVERITY[number]
    tags = None
    params = check.get('params', [])
    param_lines = []
    for i, (decl, comment) in enumerate(params):
        param_lines.append(f"        # {substitute(comment, pack)}")
        param_lines.append('        ' + substitute(decl, pack) + (',' if i < len(params) - 1 else ''))
        if i < len(params) - 1:
            param_lines.append('')
    param_block = 'param(\n' + '\n'.join(param_lines) + '\n    )' if params else 'param()'
    body = '\n'.join(('    ' + l) if l.strip() else '' for l in substitute(check['body'], pack).split('\n'))
    how = re.sub(r'`', '', substitute(check['how'], pack))
    service, permission, tags = service_of(pack, number)
    return f"""function {function_name(pack, number)} {{
    <#
    .SYNOPSIS
    {pack['benchmark']} {number}: {rec['Title']}.

    .DESCRIPTION
    {how}
    #>
    [MaesterTest(
        Id           = 'MP.{pack['code']}.{number}',
        Title        = {ps_string(rec['Title'])},
        Severity     = '{severity}',
        Product      = 'vmware-esxi',
        Feature      = '{feature_for(number)}',
        Area         = '{area_for(number, check)}',
        ResourceType = '{rt}',
        Mitre        = ({', '.join(f"'{m}'" for m in MITRE[number])}),
        Control      = ('{pack['control']}:{number}'),
        Tag          = ({', '.join(f"'{t}'" for t in [f"L{rec['Level']}", rec['Assessment']] + tags)}),
        Service      = '{service}',
        Permission   = ('{permission}'),
        Author       = '{AUTHOR}'
    )]
    [CmdletBinding()]
    [OutputType([bool])]
    {param_block}

{body}
}}
"""


SSH_VALUES = {'clientalivecountmax': '3', 'clientaliveinterval': '200'}


def remediation(number, check):
    """The Remediation action of a test: written in docs.py, or generated from its check."""
    doc = DOCS[number]
    if doc.get('f'):
        return doc['f']
    body = check['body']
    m = re.match(r"Test-__P__HostAdvancedSetting -Name '([^']+)' -Operator eq -ExpectedValue (\S+)", body)
    if m:
        name, value = m.group(1), m.group(2)
        return (f"```powershell\nGet-VMHost | Get-AdvancedSetting -Name '{name}' | Set-AdvancedSetting -Value {value} -Confirm:$false\n```\n\n"
                f"In the vSphere Client: select the host > **Configure** > **System** > **Advanced System Settings** > **Edit**, "
                f"filter for `{name}` and set it to `{value.strip(chr(39)).replace('$', '')}`.")
    m = re.match(r"Test-__P__HostService -Key '([^']+)' -Label '([^']+)'", body)
    if m:
        key, label = m.groups()
        return (f"```powershell\n$service = Get-VMHost | Get-VMHostService | Where-Object Key -eq '{key}'\n"
                f"$service | Set-VMHostService -Policy Off -Confirm:$false\n$service | Stop-VMHostService -Confirm:$false\n```\n\n"
                f"In the vSphere Client: select the host > **Configure** > **System** > **Services** > **{label}**: **Stop**, then "
                f"**Edit Startup Policy** > **Start and stop manually**.")
    m = re.match(r"Test-__P__SshConfig -Key '([^']+)' -Operator (\w+) -ExpectedValue (\S+)", body)
    if m:
        key, op, value = m.groups()
        value = SSH_VALUES.get(key, value.strip("'"))
        return (f"```powershell\n$esxcli = Get-EsxCli -VMHost (Get-VMHost <host>) -V2\n"
                f"$esxcli.system.ssh.server.config.set.Invoke(@{{ keyword = '{key}'; value = '{value}' }})\n```\n\n"
                f"Or on the host: `esxcli system ssh server config set -k {key} -v {value}` (ESXi 8.0 Update 1 or later). "
                f"The SSH daemon reads it the next time it starts.")
    raise SystemExit(f'{number}: no remediation in docs.py and none can be generated from its check')


def render_md(pack, rec, check):
    doc = DOCS[rec['Number']]
    text = lambda s: substitute(s, pack)
    parts = [f"{rec['Number']} (L{rec['Level']}) {rec['Title']}", '', text(doc['d'])]
    parts += ['', '#### Rationale', '', text(doc['r'])]
    parts += ['', '#### Impact', '', text(doc['i'])]
    if check.get('manual'):
        parts += ['', '#### Audit procedure', '', text(doc['a'])]
    parts += ['', '#### Remediation action', '', text(remediation(rec['Number'], check))]
    parts += ['', '>Note: ' + substitute(check['how'], pack)]
    note = extended_note(pack, rec['Number'])
    if note:
        parts += ['', note]
    parts += ['', '#### Related links', '']
    for url in rec['References']:
        parts.append(f'* [{url}]({url})')
    for technique in (m for m in MITRE[rec['Number']] if m != 'None'):
        parts.append(f"* [MITRE ATT&CK {technique}: {ATTACK_NAMES[technique]}](https://attack.mitre.org/techniques/{technique.replace('.', '/')}/)")
    parts.append(f"* [{pack['benchmark']} - Page {rec['Page']}]({CIS_URL})")
    parts += ['', '<!--- Results --->', '%TestResult%', '']
    return '\n'.join(parts)


# ------------------------------------------------------------------------------------------- pack files
def manifest(pack, count):
    return {
        '$schema': 'https://maester.dev/schemas/maester-pack-1.0.json',
        'Id': f"{OWNER}.cis-{pack['folder']}",
        'Guid': str(uuid.uuid5(uuid.NAMESPACE_URL, f"{REPO_URL}/{pack['folder']}")),
        'Name': f"{pack['benchmark']}",
        'Description': (f"Checks VMware ESXi {pack['esxi']} hosts and their virtual machines against the {count} recommendations "
                        f"of the {pack['benchmark']}, through vCenter Server or the host with PowerCLI. Read-only."),
        'Version': PACK_VERSION,
        'Publisher': OWNER,
        'License': 'MIT',
        'Homepage': f"{REPO_URL}/tree/main/{pack['folder']}",
        'Support': f'{REPO_URL}/issues',
        'SecurityContact': f'{REPO_URL}/security/advisories/new',
        'RequiresMaester': '>=3.0',
        'Code': pack['code'],
        'Suites': ['tests'],
        'Helpers': ['helpers'],
        'Connectors': [{
            'Service': f"{pack['code']}.vSphere",
            'DisplayName': f"VMware vSphere (vCenter Server or ESXi {pack['esxi']})",
            'File': f"connector/Connect-{pack['prefix']}VSphere.ps1",
            'Connect': f"Connect-{pack['prefix']}VSphere",
            'Test': f"Test-{pack['prefix']}VSphere",
            'Disconnect': f"Disconnect-{pack['prefix']}VSphere",
            'Permissions': {'Role': (f"Read-only (System.Anonymous, System.View, System.Read) on the vCenter Server root folder or the host, "
                                     f"propagated. {len(EXTENDED)} tests tagged Extended also need Global.Settings (Administrator for 3.22 and 3.23)."),
                            'Scopes': list(READ_ONLY)},
        }],
        'Uses': {
            'Services': [f"{pack['code']}.vSphere"],
            'GraphScopes': [],
            'Network': [],
            'Modules': [],
        },
        'Settings': {
            f"{pack['code']}.HostFilter": {'Type': 'string[]', 'Default': ['*'], 'Description': 'Names of the ESXi hosts to check, with wildcards. All connected hosts by default.'},
            f"{pack['code']}.VmFilter": {'Type': 'string[]', 'Default': ['*'], 'Description': 'Names of the virtual machines to check, with wildcards. All VMs (not templates) by default.'},
            f"{pack['code']}.NtpServers": {'Type': 'string[]', 'Default': [], 'Description': 'Approved NTP servers (2.6). Empty: any configured NTP server is accepted.'},
            f"{pack['code']}.SyslogHosts": {'Type': 'string[]', 'Default': [], 'Description': 'Approved remote log collectors as in Syslog.global.logHost (4.2). Empty: any collector is accepted.'},
            f"{pack['code']}.DcuiAccess": {'Type': 'string[]', 'Default': ['root'], 'Description': 'Users allowed in DCUI.Access (3.18).'},
            f"{pack['code']}.ExceptionUsers": {'Type': 'string[]', 'Default': [], 'Description': 'Approved lockdown mode exception users (3.19).'},
            f"{pack['code']}.MinimumBuild": {'Type': 'int', 'Default': 0, 'Description': 'Lowest ESXi build of your patch baseline (2.2). 0: list builds for a manual review.'},
        },
        'Categories': ['VMware', 'CIS benchmark', 'Infrastructure'],
        'Guide': 'maester-pack.guide.json',
        **({'Banner': 'assets/banner.png'} if banner_source(pack) else {}),
    }


def banner_source(pack):
    """The banner image for a pack (1200 x 630 PNG, at most 1 MB): tools/assets/<folder>-banner.png, or None."""
    path = os.path.join(TOOLS, 'assets', f"{pack['folder']}-banner.png")
    return path if os.path.exists(path) else None


def guide(pack, recs, stats):
    """The pack's page on packs.maester.cloud (maester-pack.guide.json)."""
    code = pack['code']
    return {
        '$schema': 'https://maester.dev/schemas/maester-pack-guide-1.0.json',
        'Summary': (f"Checks VMware ESXi {pack['esxi']} hosts and their virtual machines against the {len(recs)} recommendations "
                    f"of the {pack['benchmark']}: {stats['auto']} automatically through PowerCLI, {stats['manual']} as guided "
                    f"manual reviews. Read-only."),
        'Prerequisites': [
            {'Text': 'Install VMware PowerCLI once (VCF.PowerCLI, or VMware.PowerCLI 13.x).', 'Command': 'Install-Module VCF.PowerCLI -Scope CurrentUser'},
            {'Text': 'PowerShell 7.4 or later.'},
            {'Text': (f"An account on vCenter Server or the ESXi host with the built-in Read-only role. {len(EXTENDED)} tests "
                      f"(tagged Extended) also need Global.Settings, or the Administrator role for 3.22 and 3.23.")},
        ],
        'Connect': {
            'Steps': [
                {'Text': 'Save the credential once; Windows encrypts it for your user.',
                 'Command': 'Get-Credential auditor@vsphere.local | Export-Clixml "$env:USERPROFILE\\.vcenter.cred.xml"'},
                {'Text': 'Connect to vCenter Server (or a standalone host).',
                 'Command': (f"Connect-Maester -Service {code}.vSphere -ServiceSetting @{{ Server = 'vcenter.contoso.local'; "
                             f"CredentialPath = \"$env:USERPROFILE\\.vcenter.cred.xml\" }}")},
            ],
            'Notes': [
                'A PowerCLI session opened with Connect-VIServer before Maester runs is reused.',
                'Add SkipCertificateCheck = $true to -ServiceSetting for a lab with a self-signed certificate.',
                'Without CredentialPath, set User and the password in $env:MAESTER_' + code + '_VSPHERE_PASSWORD, or let PowerCLI ask.',
            ],
            'More': f"{REPO_URL}/tree/main/{pack['folder']}#install-and-run",
        },
        'Run': {
            'Commands': [
                {'Text': 'Only this pack', 'Command': f'Invoke-Maester -Pack {code} -SkipBuiltIn'},
                {'Text': 'With a read-only account, leave out the tests that need more', 'Command': f'Invoke-Maester -Pack {code} -SkipBuiltIn -ExcludeTag Extended'},
                {'Text': 'Level 1 only', 'Command': f'Invoke-Maester -Pack {code} -SkipBuiltIn -Tag L1'},
            ],
            'Options': [
                {'Name': f'{code}.HostFilter', 'Default': '*', 'Text': 'Names of the ESXi hosts to check, with wildcards.'},
                {'Name': f'{code}.VmFilter', 'Default': '*', 'Text': 'Names of the virtual machines to check, with wildcards.'},
                {'Name': f'{code}.NtpServers', 'Default': 'empty', 'Text': 'Approved NTP servers (2.6).'},
                {'Name': f'{code}.SyslogHosts', 'Default': 'empty', 'Text': 'Approved remote log collectors (4.2).'},
                {'Name': f'{code}.DcuiAccess', 'Default': 'root', 'Text': 'Users allowed in DCUI.Access (3.18).'},
                {'Name': f'{code}.ExceptionUsers', 'Default': 'empty', 'Text': 'Approved lockdown mode exception users (3.19).'},
                {'Name': f'{code}.MinimumBuild', 'Default': '0', 'Text': 'Lowest ESXi build of your patch baseline (2.2).'},
            ],
            'More': f"{REPO_URL}/tree/main/{pack['folder']}#settings",
        },
        'AppOnly': {'Supported': False, 'Text': 'The pack signs in to vCenter Server or the ESXi host with a vSphere account, not to Microsoft Graph.'},
        'Links': [
            {'Text': f"The {pack['benchmark']} at CIS", 'Url': CIS_URL},
            {'Text': 'Permissions the pack needs', 'Url': f"{REPO_URL}/tree/main/{pack['folder']}#permissions"},
        ],
        'Support': {'Tests': f'{REPO_URL}/issues', 'Pack': f'{REPO_URL}/issues'},
    }


def readme(pack, recs, stats):
    code = pack['code']
    rows = []
    for rec in recs:
        check = CHECKS[rec['Number']]
        mode = ('Manual review' if check.get('manual') else 'Automated') + (' (Extended)' if rec['Number'] in EXTENDED else '')
        attack = ', '.join(MITRE[rec['Number']]).replace('None', '*None*')
        rows.append(f"| MP.{code}.{rec['Number']} | L{rec['Level']} | {SEVERITY[rec['Number']]} | {rec['Title'].replace('|', '/')} | {mode} | {attack} |")
    table = '\n'.join(rows)
    by_number = lambda n: [int(x) for x in n.split('.')]
    ext_settings_ids = sorted((n for n, v in EXTENDED.items() if v == 'Global.Settings'), key=by_number)
    ext_admin_ids = sorted((n for n, v in EXTENDED.items() if v == 'Administrator'), key=by_number)
    ext_settings = f"{len(ext_settings_ids)}: {', '.join(ext_settings_ids)}"
    ext_admin = f"{len(ext_admin_ids)}: {', '.join(ext_admin_ids)}"
    return f"""# {pack['benchmark']} — Maester pack

A [Maester](https://maester.dev) pack that checks VMware ESXi {pack['esxi']} hosts and their virtual machines against the
{len(recs)} recommendations of the **{pack['benchmark']}**.

- **{stats['auto']}** recommendations are checked automatically through vCenter Server or the ESXi host (PowerCLI, `Get-EsxCli`).
- **{stats['manual']}** need a manual review (firmware, BMC, guest `tools.conf`, network design). These tests are marked
  *Investigate*, explain how to check them by hand and list the data the pack could read.
- The pack only reads configuration. It never changes a host or VM.

## Requirements

- PowerShell 7.4 or later
- [Maester](https://maester.dev) 3.0 or later
- VMware PowerCLI: `Install-Module VCF.PowerCLI -Scope CurrentUser` (or `VMware.PowerCLI` 13.x)
- An account on vCenter Server (recommended) or the ESXi host with the built-in **Read-only** role. That runs
  {len(recs) - len(EXTENDED)} of the {len(recs)} tests; the other {len(EXTENDED)} need more (see [Permissions](#permissions)).

## Install and run

```powershell
Install-MtPack {OWNER}/{REPO}/{pack['folder']}

# Save the credential once; Windows encrypts it for your user
Get-Credential auditor@vsphere.local | Export-Clixml "$env:USERPROFILE\\.vcenter.cred.xml"

# Connect: Server is the vCenter Server (or a standalone host)
Connect-Maester -Service {code}.vSphere -ServiceSetting @{{ Server = 'vcenter.contoso.local'; CredentialPath = "$env:USERPROFILE\\.vcenter.cred.xml" }}
# Or: User plus Password from -ServiceSetting or $env:MAESTER_{code}_VSPHERE_PASSWORD.
# Or: no credential, and PowerCLI asks. A session already opened with Connect-VIServer is reused.

Invoke-Maester -Pack {code} -SkipBuiltIn

# With a read-only account, leave out the {len(EXTENDED)} tests that need more (see Permissions)
Invoke-Maester -Pack {code} -SkipBuiltIn -ExcludeTag Extended
```

- After `Install-MtPack` in a PowerShell session where Maester is already loaded, run `Import-Module Maester -Force`
  (or open a new session) before `Connect-Maester`, so that Maester knows the pack's service.
- A host or vCenter Server with a self-signed certificate (a lab) needs `SkipCertificateCheck = $true` in
  `-ServiceSetting`. Without a `CredentialPath` or `User`, PowerCLI asks for the credential.

Run one section or level:

```powershell
Invoke-Maester -Pack {code} -SkipBuiltIn -TestId 'MP.{code}.7.*'   # virtual machines
Invoke-Maester -Pack {code} -SkipBuiltIn -Tag L1                   # Level 1 only
```

## Permissions

The pack only reads. The least privileges it needs:

| Privileges | Tests |
| --- | --- |
| Built-in **Read-only** role: `System.Anonymous`, `System.View`, `System.Read` | {len(recs) - len(EXTENDED)} |
| Read-only + **`Global.Settings`** | {ext_settings} |
| **Administrator** | {ext_admin} |

- The {len(EXTENDED)} tests that need more are tagged `Extended` and list the privilege in their `Permission` metadata and
  description. With a read-only account they ask for a manual review and name the privilege to grant; leave them out
  with `Invoke-Maester -ExcludeTag Extended`.
- `Global.Settings` is needed by `esxcli software acceptance get`, `esxcli system ssh server config list` and the
  lockdown exception list. It also allows changing settings, which is why it is not part of a read-only role.
- `esxcli system account list` (shell access of the `dcui` and `vpxuser` accounts) works only for an administrator.
- Measured on ESXi 8.0.3 with `tools/test/Measure-RequiredPrivilege.ps1`, on a standalone host. Through vCenter Server,
  assign the role on the vCenter root folder with *Propagate to children*.

Create the accounts with PowerCLI, connected as an administrator:

```powershell
# vCenter Server: an SSO user (create it in vSphere Client > Administration > Single Sign On > Users and Groups)
New-VIPermission -Entity (Get-Folder -NoRecursion) -Principal 'VSPHERE.LOCAL\\maester-audit' -Role (Get-VIRole -Name ReadOnly) -Propagate $true

# Standalone ESXi host: a local user without shell access
$cred = Get-Credential maester-audit          # choose its password
New-VMHostAccount -Id $cred.UserName -Password $cred.GetNetworkCredential().Password -Description 'Maester CIS audit (read-only)'
New-VIPermission -Entity (Get-Folder -NoRecursion) -Principal $cred.UserName -Role (Get-VIRole -Name ReadOnly) -Propagate $true
$cred | Export-Clixml "$env:USERPROFILE\\.maester-esxi-audit.xml"   # for CredentialPath

# For the Extended tests: a role with Global.Settings, assigned instead of Read-only
$role = New-VIRole -Name 'Maester CIS Auditor (extended)' -Privilege (Get-VIPrivilege -Id System.Anonymous, System.View, System.Read, Global.Settings)
Get-VIPermission -Entity (Get-Folder -NoRecursion) -Principal 'maester-audit' | Set-VIPermission -Role $role
```

## Settings

Set these in `maester-config.json` under `GlobalSettings`:

| Setting | Type | Default | Used by |
| --- | --- | --- | --- |
| `{code}.HostFilter` | string[] | `*` | All host tests: names of the hosts to check, with wildcards |
| `{code}.VmFilter` | string[] | `*` | All VM tests: names of the VMs to check, with wildcards |
| `{code}.NtpServers` | string[] | empty | 2.6: approved NTP servers |
| `{code}.SyslogHosts` | string[] | empty | 4.2: approved remote log collectors |
| `{code}.DcuiAccess` | string[] | `root` | 3.18: users allowed in DCUI.Access |
| `{code}.ExceptionUsers` | string[] | empty | 3.19: approved lockdown exception users |
| `{code}.MinimumBuild` | int | `0` | 2.2: lowest ESXi build of your patch baseline |

```json
{{
  "GlobalSettings": {{
    "{code}.HostFilter": ["esx*-prod*"],
    "{code}.NtpServers": ["ntp1.contoso.local", "ntp2.contoso.local"]
  }},
  "TestSettings": [
    {{ "Id": "MP.{code}.3.15", "Parameters": {{ "MaximumDays": 90 }} }}
  ]
}}
```

Tests with an organisation-specific threshold (timeouts, password age, log sizes, approved ciphers, ...) take it as a
test parameter; set it with `TestSettings`. `Get-MtTest -Id 'MP.{code}.*'` lists every test and its parameters.

## Recommendations

Each test lists the MITRE ATT&CK (Enterprise v19) techniques the recommendation helps prevent or detect, in its
`Mitre` metadata and its description. The CIS benchmark has no ATT&CK mapping; this mapping is the pack's own.
*None* marks a recommendation that no attack technique matches, such as time synchronization or login banners.

CIS does not rate severity either. Each test's severity is the pack's own rating of the risk of a finding:

- **Critical**: directly opens the host to remote compromise or ransomware (unsupported or unpatched ESXi, unsigned
  code, exposed SLP/CIM, no lockdown mode)
- **High**: weakens authentication, access control, integrity or visibility
- **Medium**: hardening that limits impact or attack surface
- **Low**: little direct security impact (banners, naming, log sizing, rarely used devices)
- **Info**: a design review with no configuration to check

The CIS profile level stays available as the tag `L1` or `L2`: `Invoke-Maester -Pack {code} -Tag L1`.

| Test | Level | Severity | Recommendation | Check | ATT&CK |
| --- | --- | --- | --- | --- | --- |
{table}

## About the benchmark

The tests follow the {pack['benchmark']} by the Center for Internet Security (CIS). The pack does not reproduce
the benchmark's text: each test names its recommendation (number, title, level and page) and explains it in this
project's own words. Download the benchmark itself from [cisecurity.org]({CIS_URL}) for the full description,
rationale and audit procedure. CIS Benchmarks is a trademark of the Center for Internet Security, Inc.

This pack is a community project. It is not affiliated with or endorsed by CIS, Broadcom or VMware.
"""


def framework_file(pack, recs):
    """The benchmark catalogue (tests/frameworks/<key>.json) that each test's Control refers to. Maester copies
    the facts of a requirement (Level, Profile, Section, ...) onto the result of the test that maps to it."""
    def section(number):
        parts = number.split('.')
        top = f"{parts[0]} {SECTIONS[parts[0]]}"
        sub = '.'.join(parts[:2])
        return f"{sub} {SECTIONS[sub]}" if len(parts) > 2 and sub in SECTIONS else top

    requirements = []
    for rec in recs:
        profiles = list(rec['Profile'])
        requirements.append({
            'Id': rec['Number'],
            'Title': rec['Title'],
            'Level': f"L{rec['Level']}",
            'Profile': [p for p in profiles if p],
            'Assessment': rec['Assessment'],
            'Section': section(rec['Number']),
        })
    return {
        'Framework': pack['control'],
        'Name': pack['framework_name'],
        'Version': pack['framework_version'],
        'Url': CIS_URL,
        'Requirements': requirements,
    }


def write_ps1(path, text):
    """Writes a PowerShell file. One with non-ASCII text (the result emoji) gets a UTF-8 BOM, so that every
    PowerShell version reads it right."""
    encoding = 'utf-8-sig' if any(ord(c) > 127 for c in text) else 'utf-8'
    with open(path, 'w', encoding=encoding, newline='\n') as f:
        f.write(text)


def build(pack):
    with open(os.path.join(TOOLS, 'data', pack['data']), encoding='utf-8') as f:
        recs = json.load(f)
    missing = [r['Number'] for r in recs if r['Number'] not in CHECKS]
    extra = [n for n in CHECKS if n not in {r['Number'] for r in recs}]
    if missing or extra:
        raise SystemExit(f"{pack['folder']}: no check for {missing}; checks without a recommendation {extra}")

    out = os.path.join(ROOT, pack['folder'])
    for sub in ('tests', 'helpers', 'connector', 'assets'):
        path = os.path.join(out, sub)
        if os.path.isdir(path):
            shutil.rmtree(path)
        if sub != 'assets':
            os.makedirs(path)
    if banner_source(pack):
        os.makedirs(os.path.join(out, 'assets'))
        shutil.copyfile(banner_source(pack), os.path.join(out, 'assets', 'banner.png'))

    for rec in recs:
        check = CHECKS[rec['Number']]
        base = os.path.join(out, 'tests', f"Test.MP.{pack['code']}.{rec['Number']}")
        write_ps1(base + '.ps1', render_ps1(pack, rec, check))
        with open(base + '.md', 'w', encoding='utf-8', newline='\n') as f:
            f.write(render_md(pack, rec, check))

    suite = {
        'Id': f"{pack['code']}.Benchmark",
        'Name': pack['benchmark'],
        'Frameworks': [{'Key': pack['control'], 'Version': pack['framework_version']}],
    }
    with open(os.path.join(out, 'tests', 'suite.json'), 'w', encoding='utf-8', newline='\n') as f:
        json.dump(suite, f, indent=2)
        f.write('\n')
    os.makedirs(os.path.join(out, 'tests', 'frameworks'))
    with open(os.path.join(out, 'tests', 'frameworks', f"{pack['control']}.json"), 'w', encoding='utf-8', newline='\n') as f:
        json.dump(framework_file(pack, recs), f, indent=2, ensure_ascii=False)
        f.write('\n')
    for template, target in (('helpers.ps1', f"helpers/{pack['prefix']}Helpers.ps1"),
                             ('connector.ps1', f"connector/Connect-{pack['prefix']}VSphere.ps1")):
        with open(os.path.join(TOOLS, 'templates', template), encoding='utf-8') as f:
            text = substitute(f.read(), pack)
        write_ps1(os.path.join(out, target), text)

    with open(os.path.join(out, 'maester-pack.json'), 'w', encoding='utf-8', newline='\n') as f:
        json.dump(manifest(pack, len(recs)), f, indent=2, ensure_ascii=False)
        f.write('\n')
    stats = {'manual': sum(1 for r in recs if CHECKS[r['Number']].get('manual')),
             'auto': sum(1 for r in recs if not CHECKS[r['Number']].get('manual'))}
    with open(os.path.join(out, 'README.md'), 'w', encoding='utf-8', newline='\n') as f:
        f.write(readme(pack, recs, stats))
    with open(os.path.join(out, 'maester-pack.guide.json'), 'w', encoding='utf-8', newline='\n') as f:
        json.dump(guide(pack, recs, stats), f, indent=2, ensure_ascii=False)
        f.write('\n')
    print(f"{pack['folder']}: {len(recs)} tests ({stats['auto']} automated, {stats['manual']} manual review)")


def check_catalogue():
    """Stops the build when the catalogue is incomplete or duplicate recommendations disagree on severity."""
    problems = []
    for name, table in (('MITRE', MITRE), ('SEVERITY', SEVERITY)):
        missing = sorted(set(CHECKS) - set(table))
        if missing:
            problems.append(f'{name} has no entry for {missing}')
    for group, numbers in SEVERITY_GROUPS.items():
        levels = {n: SEVERITY.get(n) for n in numbers}
        if len(set(levels.values())) > 1:
            problems.append(f"'{group}' mixes severities: {levels}")
    if problems:
        raise SystemExit('\n'.join(problems))


if __name__ == '__main__':
    check_catalogue()
    for p in PACKS:
        build(p)
