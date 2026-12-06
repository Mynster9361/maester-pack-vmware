**What this changes**
<!-- Pack(s) and test ID(s), e.g. esxi8: MP.CISESXI8.3.12. -->

**Checklist**

- [ ] Changes are made in `tools/` (checks.py, docs.py, templates/) and the packs are regenerated with `python tools/build_packs.py`, not edited by hand
- [ ] `Test-MtPack ./esxi8` and `Test-MtPack ./esxi9` are valid, Low risk, with no findings
- [ ] `pwsh ./tools/test/Invoke-MockRun.ps1 -Pack esxi8` (and `esxi9`) end with no errors
- [ ] New or changed guide text in `tools/docs.py` is written in your own words (no CIS benchmark text)
- [ ] `PACK_VERSION` raised in `tools/build_packs.py`, with a `## <folder> <version>` entry in `CHANGELOG.md` for each pack that changed
- [ ] Run against vCenter Server or an ESXi host: `Invoke-MtTest -Path ./esxi8 -Id <test id>` (say which result you got, and the ESXi version)
