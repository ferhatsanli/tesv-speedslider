"""Minimal Skyrim PEX reader used to sanity-check compiled scripts.
Prints objects, states, functions and the static/method calls they make.
Fails loudly if the file does not parse to the exact end."""
import struct
import sys

ARGS = {0: 0, 1: 3, 2: 3, 3: 3, 4: 3, 5: 3, 6: 3, 7: 3, 8: 3, 9: 3, 10: 2, 11: 2, 12: 2, 13: 2, 14: 2,
        15: 3, 16: 3, 17: 3, 18: 3, 19: 3, 20: 1, 21: 2, 22: 2, 23: 3, 24: 2, 25: 3, 26: 1, 27: 3,
        28: 3, 29: 3, 30: 2, 31: 2, 32: 3, 33: 3, 34: 4, 35: 4}
VARARG = {23, 24, 25}
NAMES = {23: 'callmethod', 24: 'callparent', 25: 'callstatic', 28: 'propget', 29: 'propset'}


class R:
    def __init__(self, b):
        self.b, self.o = b, 0

    def u8(self):
        v = self.b[self.o]; self.o += 1; return v

    def u16(self):
        v = struct.unpack('>H', self.b[self.o:self.o + 2])[0]; self.o += 2; return v

    def u32(self):
        v = struct.unpack('>I', self.b[self.o:self.o + 4])[0]; self.o += 4; return v

    def s32(self):
        v = struct.unpack('>i', self.b[self.o:self.o + 4])[0]; self.o += 4; return v

    def f32(self):
        v = struct.unpack('>f', self.b[self.o:self.o + 4])[0]; self.o += 4; return v

    def u64(self):
        v = struct.unpack('>Q', self.b[self.o:self.o + 8])[0]; self.o += 8; return v

    def ws(self):
        n = self.u16(); s = self.b[self.o:self.o + n].decode('latin1'); self.o += n; return s


def main(path, verbose=True):
    r = R(open(path, 'rb').read())
    assert r.u32() == 0xFA57C0DE
    r.u8(); r.u8(); r.u16(); r.u64(); r.ws(); r.ws(); r.ws()
    st = [r.ws() for _ in range(r.u16())]
    if r.u8():
        r.u64()
        for _ in range(r.u16()):
            r.u16(); r.u16(); r.u16(); r.u8(); n = r.u16(); [r.u16() for _ in range(n)]
    for _ in range(r.u16()):
        r.u16(); r.u8()

    def var():
        t = r.u8()
        if t == 0: return None
        if t == 1: return ('id', st[r.u16()])
        if t == 2: return ('str', st[r.u16()])
        if t == 3: return r.s32()
        if t == 4: return r.f32()
        if t == 5: return bool(r.u8())
        raise ValueError('bad var type %d at %d' % (t, r.o))

    calls = []

    def func(name):
        r.u16(); r.u16(); r.u32(); r.u8()
        np = r.u16(); params = [(st[r.u16()], st[r.u16()]) for _ in range(np)]
        nl = r.u16(); [(r.u16(), r.u16()) for _ in range(nl)]
        ni = r.u16()
        for _ in range(ni):
            op = r.u8()
            if op not in ARGS:
                raise ValueError('bad opcode %d in %s' % (op, name))
            a = [var() for _ in range(ARGS[op])]
            if op in VARARG:
                cnt = var()
                a += [var() for _ in range(cnt)]
            if op in NAMES:
                if op == 25:
                    calls.append('%s: %s.%s' % (name, a[0][1], a[1][1]))
                elif op == 24:
                    calls.append('%s: parent.%s' % (name, a[0][1]))
                else:
                    calls.append('%s: %s %s' % (name, NAMES[op], a[0][1]))
        return params, ni

    for _ in range(r.u16()):
        oname = st[r.u16()]; size = r.u32(); start = r.o
        parent = st[r.u16()]; r.u16(); r.u32(); r.u16()
        nv = r.u16()
        for _ in range(nv):
            r.u16(); r.u16(); r.u32(); var()
        npr = r.u16()
        for _ in range(npr):
            r.u16(); r.u16(); r.u16(); r.u32(); fl = r.u8()
            if fl & 4:
                r.u16()
            else:
                if fl & 1: func('propget')
                if fl & 2: func('propset')
        nstates = r.u16()
        funcs = []
        for _ in range(nstates):
            sname = st[r.u16()]
            for _ in range(r.u16()):
                fname = st[r.u16()]
                params, ni = func(fname)
                funcs.append((sname, fname, params, ni))
        if verbose:
            print('object %s extends %s: %d variables, %d properties, %d functions' % (oname, parent, nv, npr, len(funcs)))
            for s, f, p, n in funcs:
                print('  [%s] %s(%s) %d instr' % (s, f, ', '.join(t + ' ' + nm for nm, t in p), n))
    assert r.o == len(r.b), 'trailing bytes: %d of %d' % (r.o, len(r.b))
    return calls


if __name__ == '__main__':
    calls = main(sys.argv[1])
    if len(sys.argv) > 2:
        for c in sorted(set(calls)):
            if 'callstatic' in c or '.' in c:
                print('   ', c)
    print('PARSE OK')
