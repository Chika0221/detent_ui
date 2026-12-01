"""Check design_tokens.json and write token_validation.json.

Counts tokens and aliases, checks that every alias resolves without cycles,
and computes WCAG contrast for the representative colour pairs below in all
four themes. Run from the package root after tool/generate_tokens.py.
Exits non-zero when a pair misses its minimum.
"""
import json
import sys
from pathlib import Path

sys.dont_write_bytecode = True
sys.path.insert(0, str(Path(__file__).resolve().parent))
import generate_tokens as g  # noqa: E402

root = Path(__file__).resolve().parents[1]

aliases = sum(
    1 for t in g.flat.values()
    if isinstance(t['$value'], str) and t['$value'].startswith('{')
)
for key in g.flat:  # raises on a missing reference or a cycle
    g.resolve(key)

def luminance(key):
    components, _ = g.srgb(g.resolve(key))
    lin = [c / 12.92 if c <= 0.04045 else ((c + 0.055) / 1.055) ** 2.4 for c in components]
    return 0.2126 * lin[0] + 0.7152 * lin[1] + 0.0722 * lin[2]

def ratio(mode, fg, bg):
    a = luminance(f'semantic.{mode}.color.{fg}')
    b = luminance(f'semantic.{mode}.color.{bg}')
    return (max(a, b) + 0.05) / (min(a, b) + 0.05)

TEXT, UI = 4.5, 3
PAIRS = [
    ('text.primary', 'bg.canvas', TEXT),
    ('text.primary', 'bg.raised', TEXT),
    ('text.secondary', 'bg.canvas', TEXT),
    ('text.secondary', 'bg.raised', TEXT),
    ('text.secondary', 'bg.inset', TEXT),
    ('text.secondary', 'state.hover', TEXT),
    ('text.inverse', 'bg.display', TEXT),
    ('action.onPrimary', 'action.primary', TEXT),
    ('action.primary', 'bg.display', UI),
    ('border.control', 'bg.canvas', UI),
    ('border.control', 'bg.raised', UI),
    ('border.control', 'bg.inset', UI),
    ('focus.ring', 'bg.canvas', UI),
    ('focus.ring', 'bg.raised', UI),
    ('status.danger', 'bg.canvas', TEXT),
    ('status.danger', 'bg.raised', TEXT),
    ('status.success', 'bg.canvas', TEXT),
    ('status.warning', 'bg.canvas', TEXT),
    ('status.warning', 'bg.raised', TEXT),
    ('status.info', 'bg.canvas', TEXT),
    ('status.onDanger', 'status.danger', TEXT),
]

pairs = []
for mode in ('light', 'dark', 'highLight', 'highDark'):
    for fg, bg, minimum in PAIRS:
        r = ratio(mode, fg, bg)
        pairs.append({
            'mode': mode, 'foreground': fg, 'background': bg,
            'ratio': round(r, 3), 'minimum': minimum, 'pass': r >= minimum,
        })

path = root / 'token_validation.json'
previous = json.loads(path.read_text()) if path.exists() else {}
report = {
    'tokens': len(g.flat),
    'aliases': aliases,
    'unresolvedAliases': 0,
    'cycles': 0,
    'contrastPairs': pairs,
    'scope': 'Selected color pairs only; not full accessibility certification.',
}
for key in ('elevationFormulaChecks', 'buttonSurfaceHeight', 'buttonPhysicalHeight',
            'buttonLayoutHeight', 'focusClearancePerSide'):
    if key in previous:
        report[key] = previous[key]
path.write_text(json.dumps(report, ensure_ascii=False, indent=2) + '\n')

failed = [p for p in pairs if not p['pass']]
for p in failed:
    print(f"FAIL {p['mode']}: {p['foreground']} on {p['background']} = {p['ratio']} (< {p['minimum']})")
print(f'{len(pairs) - len(failed)}/{len(pairs)} contrast pairs pass.')
sys.exit(1 if failed else 0)
