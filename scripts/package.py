"""Build the installable ZIP. Run tests/verify.py locally before tagging."""
from pathlib import Path
import os
import re
from zipfile import ZipFile, ZipInfo, ZIP_DEFLATED
from voices import clips

root = Path(__file__).resolve().parents[1]
addon = root / 'DBM-PhoenixVoice'
toc = addon / (addon.name + '.toc')
manifest = toc.read_text(encoding='utf-8-sig')
tag = 'v' + re.search(r'^## Version: (\d+\.\d+\.\d+)$', manifest, re.M)[1]
if os.getenv('GITHUB_REF_TYPE') == 'tag' and os.getenv('GITHUB_REF_NAME') != tag:
    raise SystemExit('Release tag must match ' + tag)
lua = [addon / line.strip() for line in manifest.splitlines() if line.strip().endswith('.lua')]
audio = sorted((addon / 'PositionVoice').glob('*/*.ogg'))
out = root / '.release' / f'{addon.name}-{tag}-forever.zip'
out.parent.mkdir(exist_ok=True)

def put(name, data):
    info = ZipInfo(f'{addon.name}/{name}')
    info.create_system = 3
    info.external_attr = 0o100644 << 16
    archive.writestr(info, data, compress_type=ZIP_DEFLATED)

with ZipFile(out.with_suffix('.tmp'), 'w') as archive:
    for path in [toc, *lua, *audio]:
        data = path.read_bytes()
        if path.name == 'Queue.lua':
            data = data.replace(b'ns.packed = false', b'ns.packed = true')
        put(path.relative_to(addon).as_posix(), data)
    for name, data in clips():
        put(name, data)
out.with_suffix('.tmp').replace(out)
print(out.name, len(archive.filelist), 'files')
