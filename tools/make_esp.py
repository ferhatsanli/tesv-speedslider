"""Generate a small Skyrim SE/AE plugin (ESP, optionally ESL flagged) from a JSON spec.

Proven in game (Speed Slider): one Start-Game-Enabled quest carrying a script,
plus a player alias carrying alias scripts (for MCM: SKI_PlayerLoadGameAlias).
Record layout was checked against SkyUI's own example MCM plugin.

Usage: make_esp.py spec.json out.esp

spec.json:
{
  "author": "ibexinlowlands",
  "description": "One line about the mod",
  "esl": true,
  "quests": [
    {
      "editor_id": "MyModQuest",
      "name": "My Mod",
      "script": "MyModConfig",
      "player_alias_scripts": ["SKI_PlayerLoadGameAlias"]
    }
  ]
}

Script properties are intentionally not supported: set values in script code
(OnInit / OnConfigInit / variable initialisers) instead. That path is proven and
avoids hand-written VMAD property data that cannot be tested here.
"""
import json
import struct
import sys

FIRST_ID = 0x800  # first FormID allowed in ESL range; high byte = master count (1 = Skyrim.esm)


def zstr(s):
    return s.encode('ascii') + b'\x00'


def wstr(s):
    b = s.encode('ascii')
    return struct.pack('<H', len(b)) + b


def sub(typ, data):
    assert len(data) < 0x10000, typ
    return typ.encode('ascii') + struct.pack('<H', len(data)) + data


def record(typ, formid, data, flags=0):
    # SSE record header: type, size, flags, formid, version control, form version 44, unknown
    return typ.encode('ascii') + struct.pack('<IIIIHH', len(data), flags, formid, 0, 44, 0) + data


def group(label, data):
    return b'GRUP' + struct.pack('<I', 24 + len(data)) + label.encode('ascii') + struct.pack('<iIHH', 0, 0, 44, 0) + data


def script_entry(name):
    return wstr(name) + struct.pack('<BH', 0, 0)  # status local, 0 properties


def quest_record(q, formid):
    alias_scripts = q.get('player_alias_scripts', [])
    v = struct.pack('<hhH', 5, 2, 1 if q.get('script') else 0)
    if q.get('script'):
        v += script_entry(q['script'])
    v += struct.pack('<bH', 2, 0) + wstr('')  # quest fragments: none (file name always present)
    if alias_scripts:
        v += struct.pack('<H', 1)
        v += struct.pack('<HhI', 0, 0, formid)  # alias object: unused, alias id 0, owning quest
        v += struct.pack('<hhH', 5, 2, len(alias_scripts))
        for s in alias_scripts:
            v += script_entry(s)
    else:
        v += struct.pack('<H', 0)

    d = sub('EDID', zstr(q['editor_id']))
    d += sub('VMAD', v)
    d += sub('FULL', zstr(q.get('name', q['editor_id'])))
    d += sub('DNAM', struct.pack('<HBBII', 0x0111, 0, 0, 0, 0))  # Start Game Enabled + Run Once (as SkyUI example)
    d += sub('NEXT', b'')
    if alias_scripts:
        d += sub('ANAM', struct.pack('<I', 1))
        d += sub('ALST', struct.pack('<I', 0))
        d += sub('ALID', zstr('PlayerAlias'))
        d += sub('FNAM', struct.pack('<I', 0))
        d += sub('ALFR', struct.pack('<I', 0x00000014))  # forced reference: PlayerRef
        d += sub('VTCK', struct.pack('<I', 0))
        d += sub('ALED', b'')
    else:
        d += sub('ANAM', struct.pack('<I', 0))
    return record('QUST', formid, d)


def main(spec_path, out):
    spec = json.load(open(spec_path))
    quests = spec.get('quests', [])
    recs = b''.join(quest_record(q, 0x01000000 | (FIRST_ID + i)) for i, q in enumerate(quests))
    body = group('QUST', recs) if quests else b''
    num = len(quests) + (1 if quests else 0)
    h = sub('HEDR', struct.pack('<fII', 1.71, num, FIRST_ID + len(quests)))
    h += sub('CNAM', zstr(spec.get('author', 'Unknown')))
    if spec.get('description'):
        h += sub('SNAM', zstr(spec['description']))
    h += sub('MAST', zstr('Skyrim.esm')) + sub('DATA', struct.pack('<Q', 0))
    tes4 = record('TES4', 0, h, flags=0x200 if spec.get('esl', True) else 0)
    open(out, 'wb').write(tes4 + body)
    verify(out)


def verify(path):
    """Walk the file and check every record/subrecord size adds up."""
    b = open(path, 'rb').read()
    o = 0
    while o < len(b):
        t = b[o:o + 4]
        if t == b'GRUP':
            size = struct.unpack('<I', b[o + 4:o + 8])[0]
            assert o + size <= len(b), 'group overflows file'
            o += 24
            continue
        size = struct.unpack('<I', b[o + 4:o + 8])[0]
        data, p = b[o + 24:o + 24 + size], 0
        while p < len(data):
            n = struct.unpack('<H', data[p + 4:p + 6])[0]
            p += 6 + n
        assert p == len(data), 'bad subrecords in %s' % t
        o += 24 + size
    assert o == len(b)
    print('OK  %s (%d bytes)' % (path, len(b)))


if __name__ == '__main__':
    main(sys.argv[1], sys.argv[2])
