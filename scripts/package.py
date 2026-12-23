"""Build an installable WoW Forever ZIP from the standalone addon only."""
from pathlib import Path
import os
import re
from zipfile import ZipFile, ZipInfo, ZIP_DEFLATED

root = Path(__file__).resolve().parents[1]
addon = root / 'DBM-PhoenixVoice'
toc = addon / (addon.name + '.toc')
manifest = toc.read_text(encoding='utf-8-sig')
version = re.search(r'^## Version: (\d+\.\d+\.\d+)$', manifest, re.M)[1]
tag = 'v' + version
if os.getenv('GITHUB_REF_TYPE') == 'tag' and os.getenv('GITHUB_REF_NAME') != tag:
    raise SystemExit('Release tag must match ' + tag)
lua = [addon / line.strip() for line in manifest.splitlines() if line.strip().endswith('.lua')]
audio = sorted((addon / 'PositionVoice').glob('*/*.ogg'))
files = [toc, *lua, *audio]
if len(audio) != 1263 or len(lua) != 4 or len(set(files)) != len(files):
    raise SystemExit('Unexpected audio or Lua manifest')
if set(files) != {p for p in addon.rglob('*') if p.is_file()}:
    raise SystemExit('Unexpected or missing file in the addon folder')

out = root / '.release' / f'{addon.name}-{tag}-forever.zip'
out.parent.mkdir(exist_ok=True)
with ZipFile(out, 'w') as archive:
    for path in files:
        name = path.relative_to(root).as_posix()
        info = ZipInfo(name)
        info.create_system = 3
        info.external_attr = 0o100644 << 16
        archive.writestr(info, path.read_bytes(), compress_type=ZIP_DEFLATED)
with ZipFile(out) as archive:
    for path in files:
        if archive.read(path.relative_to(root).as_posix()) != path.read_bytes():
            raise SystemExit(f'ZIP mismatch for {path.name}')
print(out.name, len(files), 'verified files')
