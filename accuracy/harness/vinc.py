# vinc.py <testlibm-data>: print "<fn> <x as %a> <f(x) approx>" for each line
import sys, math
def b2f(s):
    m, e = s.split('E')
    neg = m.startswith('-'); m = m.lstrip('+-')
    i, f = m.split('.')
    v = int(i + f, 2); n = len(f)
    return (-1 if neg else 1) * math.ldexp(v, int(e) - n), len(i + f)
for l in open(sys.argv[1]):
    t = l.split()
    if len(t) < 4 or t[0] != 'N': continue
    x, px = b2f(t[2]); y, py = b2f(t[3])
    print(t[1], float.hex(x), repr(y), px)
