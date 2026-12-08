# collect128.py <run dir>: one line per (function, lib) cell, the largest error over its runs:
#   binary128 <fn> <lib> search <err, 3 digits rounded up as the paper prints it> <input> <runs>
# runs: <elapsed>s*<threads>,t=<threshold> for each run, ';'-separated.
import sys, os, re, glob
D = sys.argv[1]
def val(e):
    return float('inf') if e in ('Inf', 'NaN') else float(e)
def paper(e):
    e = e.replace('inf', 'Inf').replace('nan', 'NaN')
    if 'e' in e and e not in ('Inf',):
        m, x = e.split('e')
        if int(x) == 2: return '%d' % round(float(m) * 100)
        return '%se%d' % (m, int(x))
    return e
best = {}
for p in sorted(glob.glob(D + '/out/*.txt')):
    lib, f, t = os.path.basename(p)[:-4].split('-')
    txt = open(p).read()
    el = re.search(r'elapsed (\d+) s threads (\d+) threshold (\d+)', txt)
    if not el: continue
    name = 'mylgamma' if f == 'lgamma' else f
    m = re.search(r'^(?:NEW )?%s -?\d+ -?\d+ (\S+)(?: \[\S+\])? \[(\S+)\]' % name, txt, re.M)
    if not m: continue
    k = (f, lib)
    e = paper(m.group(2)); x = m.group(1)
    runs = best.get(k, (None, None, []))[2] + ['%ss*%s,t=%s' % el.groups()]
    if k not in best or val(e) > val(best[k][0]):
        best[k] = (e, x, runs)
    else:
        best[k] = (best[k][0], best[k][1], runs)
order = [l.split()[1] for l in open(sys.argv[2])] if len(sys.argv) > 2 else None
keys = sorted(best, key=lambda k: ((order.index(k[0]) if order and k[0] in order else 999), k[0], ['new', 'main', 'glibc'].index(k[1])))
for k in keys:
    e, x, runs = best[k]
    print('binary128', k[0], k[1], 'search', e, x, ';'.join(runs))
