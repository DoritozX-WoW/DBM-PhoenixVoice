"""Join pre-recorded 16 kHz mono clips. No speech model or game install required."""
from concurrent.futures import ThreadPoolExecutor
from functools import lru_cache
from itertools import combinations
from io import BytesIO
from pathlib import Path
import re

import soundfile as sf

ROOT = Path(__file__).resolve().parents[1]
CLASSES = 'WARRIOR PALADIN HUNTER ROGUE PRIEST SHAMAN MAGE WARLOCK DRUID'.split()
SLOTS = ['self'] + [f'p{i}' for i in range(1, 5)] + [
    f'g{i}s{j}' for i in range(1, 9) for j in range(1, 6)]
RATE = 16000


def layouts():
    source = (ROOT / 'DBM-PhoenixVoice' / 'Calls.lua').read_text(encoding='utf-8-sig')
    groups = {}
    for boss, bank, ids in re.findall(
            r'\{\d+, "(\w+)", "[^"]+", "([a-z]+)", \w+, \{([\d, ]+)\}', source):
        groups.setdefault(boss, []).append([bank] * len(ids.split(',')))
    if sum(map(len, groups.values())) != 25:
        raise ValueError('Unexpected call catalog')
    # Each enabled option can cover multiple aura IDs. Only render reachable lanes.
    for group in groups.values():
        for n in range(1, len(group) + 1):
            for subset in combinations(group, n):
                names = sum(subset, [])
                profile = len(names) if len(names) > 2 else 0
                for i, bank in enumerate(names):
                    lane = f'_{profile}_{i+1}' if profile else ('2' if i else '')
                    yield bank, lane, profile, i


def jobs():
    for bank, lane, profile, i in sorted(set(layouts())):
        plain = bool(lane)
        for slot in SLOTS:
            for token in ([] if slot == 'self' else CLASSES) + (['plain'] if plain else []):
                yield bank, lane, profile, i, slot, token


@lru_cache(maxsize=None)
def pcm(profile, name):
    with sf.SoundFile(ROOT / 'media' / str(profile) / (name + '.flac')) as f:
        if f.samplerate != RATE or f.channels != 1:
            raise ValueError(name)
        return bytes(f.buffer_read(-1, dtype='int16'))


def encode(job):
    bank, lane, profile, i, slot, token = job
    width = {0: 2360, 3: 1630, 4: 1230}[profile]
    words = [slot, bank] if token == 'plain' else [slot, token, bank]
    if bank == 'chaos' and i == 1:
        # First Umbrinoth clip is shorter than the other double calls.
        width = 2080
    gap = bytes(480 if profile else 906)
    line = gap.join(pcm(profile, word) for word in words)
    if len(line) > (width - 50) * 32:
        raise ValueError(f'Voice too long for lane: {job}')
    data = bytes(i * width * 32) + line
    out = BytesIO()
    with sf.SoundFile(out, 'w', RATE, 1, format='OGG', subtype='VORBIS', compression_level=.72) as f:
        f.buffer_write(data, dtype='int16')
    return f'CallVoice/{bank}{lane}/{token}/{slot}.ogg', out.getvalue()


def clips():
    with ThreadPoolExecutor(max_workers=5) as pool:
        yield from pool.map(encode, jobs())
