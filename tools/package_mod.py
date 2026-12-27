"""Package a staged Data-folder layout into a Vortex/MO2/Nexus ready zip.

Usage: package_mod.py <stage_dir> <out.zip> --name "Mod Name" --version 1.0.0 \
           --author ibexinlowlands --description "..." [--group Gameplay ...]

- writes <stage>/fomod/info.xml (Vortex and MO2 read name, author, version from it;
  with no ModuleConfig.xml it installs as a plain archive, no installer screens)
- zips the stage folder so its contents sit at the archive root (Data layout)
- keep the same zip name for every version (e.g. MyMod.zip): Vortex identifies
  manually installed archives by file name, so a stable name makes it offer "Replace"
"""
import argparse
import os
import xml.sax.saxutils as su
import zipfile


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument('stage')
    ap.add_argument('out')
    ap.add_argument('--name', required=True)
    ap.add_argument('--version', required=True)
    ap.add_argument('--author', required=True)
    ap.add_argument('--description', default='')
    ap.add_argument('--group', action='append', default=[])
    a = ap.parse_args()

    os.makedirs(os.path.join(a.stage, 'fomod'), exist_ok=True)
    groups = ''.join('\t\t<element>%s</element>\n' % su.escape(g) for g in a.group)
    xml = ('<?xml version="1.0" encoding="UTF-8"?>\n<fomod>\n'
           '\t<Name>%s</Name>\n\t<Author>%s</Author>\n\t<Version>%s</Version>\n'
           '\t<Description>%s</Description>\n\t<Groups>\n%s\t</Groups>\n</fomod>\n') % (
        su.escape(a.name), su.escape(a.author), su.escape(a.version), su.escape(a.description), groups)
    open(os.path.join(a.stage, 'fomod', 'info.xml'), 'w', encoding='utf-8').write(xml)

    with zipfile.ZipFile(a.out, 'w', zipfile.ZIP_DEFLATED) as z:
        for root, _, files in os.walk(a.stage):
            for f in sorted(files):
                p = os.path.join(root, f)
                z.write(p, os.path.relpath(p, a.stage))
    zf = zipfile.ZipFile(a.out)
    assert zf.testzip() is None
    for i in zf.infolist():
        print('  %-50s %8d' % (i.filename, i.file_size))
    print('OK  %s' % a.out)


if __name__ == '__main__':
    main()
