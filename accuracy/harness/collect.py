# collect.py <pa dir>: summarize the runs as lines
#   <format> <function> <lib> <method> <err (3 digits rounded up, paper style)> <input> [elapsed]
# format binary32/binary64/binary80, lib new/main/flt/fix, method exh/search
import sys, os, re, glob
D = sys.argv[1]
def paper(s):
    # check_exhaustive prints %.2RUe (3 digits rounded up); re-print in the paper's style
    if s in ('inf', 'Inf'): return 'Inf'
    if s in ('nan', '-nan', 'NaN'): return 'NaN'
    v = float(s)
    if v < 0.999: return '%.3f' % v
    if v < 9.99: return '%.2f' % v
    if v < 99.9: return '%.1f' % v
    m, e = ('%.2e' % v).split('e')
    return '%d' % round(float(m) * 100) if int(e) == 2 else '%se%d' % (m, int(e))
for p in sorted(glob.glob(D + '/out32/*.txt')):
    f = os.path.basename(p)[:-4]
    if f.startswith('single-'): continue
    t = open(p).read()
    if 'elapsed' not in t: continue
    el = re.search(r'elapsed (\d+) s threads (\d+)', t).groups()
    for blk in t.split('LIB ')[1:]:
        lib = blk.split()[0]
        x = re.search(r'for x=(\S+)', blk)
        e = re.search(r'maxerr=(\S+) ulp', blk).group(1)
        n = int(re.search(r'errors=(\d+)', blk).group(1))
        err = '0.500' if n == 0 else paper(e)
        print('binary32', f, lib, 'exh', err, x.group(1) if x else '-', '%ss*%s' % el)
def val(e):
    return float('inf') if e in ('Inf', 'NaN') else float(e)
best = {}
for ty, fmt in (('FLOAT', 'binary32'), ('DOUBLE', 'binary64'), ('LDOUBLE', 'binary80')):
    for p in sorted(glob.glob('%s/out-%s/*.txt' % (D, ty))):
        parts = os.path.basename(p)[:-4].split('-')
        lib, f = parts[0], parts[1]
        t = open(p).read()
        if 'elapsed' not in t: continue
        el = re.search(r'elapsed (\d+) s threads (\d+) threshold (\d+)', t).groups()
        m = re.search(r'^(?:NEW )?\S+ -?\d+ -?\d+ (\S+)(?: \[\S+\])? \[(\S+)\]', t, re.M)
        if not m: continue
        e = m.group(2).replace('inf', 'Inf').replace('nan', 'NaN')
        if 'e' in e and e not in ('Inf',):
            mm, ee = e.split('e'); e = '%d' % round(float(mm) * 100) if int(ee) == 2 else '%se%d' % (mm, int(ee))
        k = (fmt, f, lib)
        runs = best.get(k, (None, None, []))[2] + ['%ss*%s,t=%s' % el]
        if k not in best or val(e) > val(best[k][0]):
            best[k] = (e, m.group(1).replace('l,', ',').rstrip('l'), runs)
        else:
            best[k] = (best[k][0], best[k][1], runs)
for k in sorted(best):
    e, x, runs = best[k]
    print(k[0], k[1], k[2], 'search', e, x, ';'.join(runs))
