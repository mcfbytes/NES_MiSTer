#!/bin/sh
# SPDX-License-Identifier: GPL-3.0-or-later
# The core's DE10 text (MISTER_DE25 undefined) is upstream's, and de25/rtl/vm2413 its files with the listed edits.
# usage: tb/de25/nes_de10_same.sh [BASE]   (default: the last upstream commit merged; docs/DE25-NES.md)
set -eu
cd "$(dirname "$0")/../.."
exec python3 -I - "${1:-ea777285778d91c05ae4001e61acd490985960da}" <<'EOF'
import difflib, re, subprocess, sys
BASE = sys.argv[1]
EXCEPT = {   # file: (the port's line, upstream's line); the LW capability string, empty without MISTER_LW
    'NES.sv': [('"NES;", `SYS_LW_CAPS "SS3E000000:200000,UART31250,MIDI;",', '"NES;SS3E000000:200000,UART31250,MIDI;",')],
}
COPIES = {'controller': (3, 1), 'envelopegenerator': (3, 0), 'voicememory': (1, 1), 'voicerom': (1, 1)}
OK_EDIT = re.compile(rb'\s*(when others => null;|type \w+ is array \((\w+)(\'range)?\) of .*)\r?$')
def git(*a):
    return subprocess.run(('git',) + a, stdout=subprocess.PIPE, check=True).stdout
def read(text, de25):
    out, st = [], []
    for l in text.split('\n'):
        m = re.match(r'\s*`(ifdef|ifndef|else|elsif|endif)\b\s*(\w*)', l)
        if m:
            k, n = m[1], m[2]
            if k in ('ifdef', 'ifndef'):
                st.append(((k == 'ifdef') == de25) if n == 'MISTER_DE25' else None)
                if st[-1] is not None: continue
            elif k == 'elsif' and (n == 'MISTER_DE25' or st[-1] is not None):
                sys.exit('nes_de10_same: `elsif on a MISTER_DE25 guard is not read')
            elif k == 'else' and st[-1] is not None: st[-1] = not st[-1]; continue
            elif k == 'endif' and st.pop() is not None: continue
        if all(s is not False for s in st): out.append(l)
    return '\n'.join(out)
bad = n = guarded = 0
def fail(m):
    global bad; bad += 1; print('FAIL ' + m)
up = set(git('ls-tree', '-r', '--name-only', BASE, '--', 'rtl', 'NES.sv', 'NES.sdc', 'files.qip').decode().split('\n')) - {''}
mine = set(git('ls-files', '--', 'rtl', 'NES.sv', 'NES.sdc', 'files.qip').decode().split('\n')) - {''}
for f in sorted(up ^ mine):
    fail('%s: only in %s' % (f, 'upstream' if f in up else 'the port'))
for f in sorted(up & mine):
    n += 1
    a, b = open(f, 'rb').read(), git('show', BASE + ':' + f)
    if a == b: continue
    if not f.endswith(('.v', '.sv')):
        fail('%s: not upstream\'s' % f); continue
    a, b = a.decode('latin-1'), b.decode('latin-1')
    d10 = read(a, False)
    for x, y in EXCEPT.get(f, []):
        if d10.count(x) != 1: fail('%s: the excepted line is not there once: %s' % (f, x))
        d10 = d10.replace(x, y)
    if d10.rstrip('\n') != b.rstrip('\n'):
        l = next((l for l in difflib.unified_diff(b.split('\n'), d10.split('\n'), 'upstream', f, lineterm='', n=0) if l[:2] == '@@'), '')
        fail('%s: the DE10 text is not upstream\'s, first at %s' % (f, l))
    elif 'MISTER_DE25' in a:
        guarded += 1
        if read(a, True) == read(a, False): fail('%s: its guards change nothing' % f)
for f, (plus, minus) in COPIES.items():
    n += 1
    a = git('show', '%s:rtl/SOUND/OPLL/VM2413/%s.vhd' % (BASE, f)).split(b'\n')
    b = open('de25/rtl/vm2413/%s.vhd' % f, 'rb').read().split(b'\n')
    d = [l for l in difflib.diff_bytes(difflib.unified_diff, a, b, lineterm=b'', n=0) if l[:3] not in (b'---', b'+++') and l[:1] in b'+-']
    got = (sum(l[:1] == b'+' for l in d), sum(l[:1] == b'-' for l in d))
    if got != (plus, minus) or not all(OK_EDIT.match(l[1:]) for l in d):
        fail('de25/rtl/vm2413/%s.vhd: not upstream\'s file with the listed edits %s, but %s' % (f, (plus, minus), got))
print('%s: nes_de10_same %d files, %d with DE25 guards, %d failures (base %s)' % ('FAILED' if bad else 'PASSED', n, guarded, bad, BASE[:7]))
sys.exit(1 if bad else 0)
EOF
