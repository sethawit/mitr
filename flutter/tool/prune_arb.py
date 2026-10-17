"""Remove translations that nothing under lib/ uses any more.

Usage: python3 tool/prune_arb.py [--dry-run]
ARB keys are matched as `.key` identifiers outside the generated
app_localizations*.dart files; both ARB files keep key order and `@key`
metadata for the keys that stay. Seed overlay entries are kept only while
their Thai text still appears in lib/data/mock.
"""
import json, pathlib, re, sys

ROOT = pathlib.Path(__file__).resolve().parent.parent
ARBS = [ROOT / 'lib/l10n/app_th.arb', ROOT / 'lib/l10n/app_en.arb']
SEED = ROOT / 'assets/i18n/seed_en.json'

src = '\n'.join(
    p.read_text()
    for p in (ROOT / 'lib').rglob('*.dart')
    if not p.name.startswith('app_localizations')
)
used = set(re.findall(r'\.([a-zA-Z_]\w*)', src))

template = json.loads(ARBS[0].read_text())
unused = [k for k in template if not k.startswith('@') and k not in used]
seed_src = '\n'.join(p.read_text() for p in (ROOT / 'lib/data/mock').glob('*.dart'))
seed = json.loads(SEED.read_text())
stale = [k for k in seed if k not in seed_src]
print('\n'.join(unused + stale) or 'nothing unused')
print(f'{len(unused)} ARB keys, {len(stale)} seed entries unused', file=sys.stderr)
if '--dry-run' in sys.argv:
    sys.exit(0)
SEED.write_text(json.dumps({k: v for k, v in seed.items() if k not in stale}, ensure_ascii=False, indent=2) + '\n')
drop = set(unused) | {'@' + k for k in unused}
for arb in ARBS:
    data = json.loads(arb.read_text())
    kept = {k: v for k, v in data.items() if k not in drop}
    arb.write_text(json.dumps(kept, ensure_ascii=False, indent=2) + '\n')
