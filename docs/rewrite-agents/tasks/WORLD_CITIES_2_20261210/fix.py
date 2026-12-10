"""One-off: apply the browser fact-check (notes.md) to build.py — new slugs, names and relations."""
import re
from pathlib import Path

p = Path(__file__).with_name("build.py")
s = p.read_text(encoding="utf-8")

from fix_b import SLUGS as SB, NAMES as NB, REL as RB
SLUGS, NAMES, REL = dict(SB), dict(NB), dict(RB)
try:
    from fix_a import SLUGS as SA, NAMES as NA, REL as RA
    SLUGS.update(SA); NAMES.update(NA); REL.update(RA)
except ImportError:
    pass


def patch(iid, slug=None, name=None, rel=None):
    global s
    pat = re.compile(r'(city\("[A-Z]{2}", "%s", )"([^"]*)"(, )"([^"]*)"(, )"([^"]*)"(,\s*)"([^"]*)"(,\s*)"([^"]*)"\)' % re.escape(iid))
    m = pat.search(s)
    assert m, iid
    g = list(m.groups())
    if slug:
        g[1] = slug
    if name:
        g[3], g[5] = name
    if rel:
        g[7], g[9] = rel
    new = g[0] + '"%s"%s"%s"%s"%s"%s"%s"%s"%s")' % tuple(g[1:])
    s = s[:m.start()] + new + s[m.end():]


for iid in set(SLUGS) | set(NAMES) | set(REL):
    patch(iid, SLUGS.get(iid), NAMES.get(iid), REL.get(iid))
p.write_text(s, encoding="utf-8", newline="\n")
print("patched", len(set(SLUGS) | set(NAMES) | set(REL)))
