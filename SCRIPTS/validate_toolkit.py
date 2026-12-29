"""Offline package structure checks; no Windows runtime claims."""
import json, pathlib, re
ROOT=pathlib.Path(__file__).resolve().parents[1]
r=json.loads((ROOT/'TOOLKIT_REGISTRY.json').read_text(encoding='utf-8'))
for category in ('tools','references','skills'):
    ids=[row.get('id') or row['name'] for row in r[category]]
    assert len(ids)==len(set(ids)), f'duplicate {category}'
for row in r['tools']:
    assert row['source'].startswith('https://') and row['license'] and row['review']
    assert row['executables'] and row['status'].startswith('NOT_INSTALLED')
for item in r['skills']:
    p=ROOT/item['source']
    content=p.read_text(encoding='utf-8')
    assert re.match(r'^---\nname: '+re.escape(item['name'])+r'\ndescription: ".+"\n---',content)
    assert not item['installed'] and not item['runtime_tested']
    assert p.parent.name==item['name']
for name in ['INSTALL.ps1','VERIFY.ps1','SCRIPTS/Inventory.ps1','AGENTS.md','ANTIGRAVITY-SETUP.md']:
    assert (ROOT/name).is_file(), name
install=(ROOT/'INSTALL.ps1').read_text(encoding='utf-8')
verify=(ROOT/'VERIFY.ps1').read_text(encoding='utf-8')
assert 'AUDIT ONLY' in install and 'ShouldProcess' in install and 'Read-Host' in install and 'Get-FileHash' in install
assert 'Assert-SIIsolatedRoot' in install and 'NOT_TESTED' in verify
assert 'Invoke-WebRequest' not in install and 'Start-Process' not in install
print(f"PASS structural checks: {len(r['tools'])} tools, {len(r['references'])} references, {len(r['skills'])} original skills. PowerShell runtime NOT_TESTED.")
