"""Offline validation of the playable bank, including timing and fallback variants."""
from pathlib import Path
from io import BytesIO
import sys
from zipfile import ZipFile
import soundfile as sf

root = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(root / 'scripts'))
from voices import jobs

name = 'DBM-PhoenixVoice'
src = root / name
variants = {f'{name}/CallVoice/{b}{lane}/{role}/{slot}.ogg': (b, n, i)
            for b, lane, n, i, slot, role in jobs()}
expected = {f.relative_to(root).as_posix() for f in src.rglob('*') if f.is_file()}
with ZipFile(sys.argv[1]) as z:
    assert set(z.namelist()) == expected | variants.keys()
    assert len(z.namelist()) == len(set(z.namelist()))
    for key in expected:
        data = (root / key).read_bytes()
        if key == name + '/Queue.lua':
            data = data.replace(b'ns.packed = false', b'ns.packed = true')
            assert b'ns.packed = true' in data
        assert z.read(key) == data, key
    for key, (bank, profile, index) in variants.items():
        width = {0: 2.08 if bank == 'chaos' else 2.36, 3: 1.63, 4: 1.23}[profile]
        with sf.SoundFile(BytesIO(z.read(key))) as f:
            assert f.subtype == 'VORBIS' and f.channels == 1 and f.samplerate == 16000, key
            assert f.frames / 16000 < min(5, (index + 1) * width - .04), key
            start = round(index * width * 16000)
            x = f.read()
            assert abs(x[start:]).max() > .1, key
            if start:
                assert abs(x[:start - 320]).max() < .004, key
    print(len(variants), 'native callouts decoded, all lanes within playback limits')
    print(len(expected), 'base files checked, no duplicate or unexpected files')
