"""Rewrite the source/user/machine strings in a compiled PEX header.
Usage: pex_clean_header.py <file.pex> <SourceName.psc> <author> [machine]
The header strings sit before the string table and nothing points into them by
offset, so they can be replaced safely."""
import struct
import sys


def main(path, source, user, machine='Build'):
    b = open(path, 'rb').read()
    assert b[:4] == b'\xfa\x57\xc0\xde', 'not a Skyrim PEX file'

    def skip(o):
        n = struct.unpack('>H', b[o:o + 2])[0]
        return o + 2 + n

    end = skip(skip(skip(16)))

    def ws(s):
        e = s.encode('ascii')
        return struct.pack('>H', len(e)) + e

    open(path, 'wb').write(b[:16] + ws(source) + ws(user) + ws(machine) + b[end:])


if __name__ == '__main__':
    main(*sys.argv[1:])
