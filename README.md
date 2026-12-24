<img src="docs/cover.png" width="96" align="right" alt="Phoenix Voice">

# DBM Phoenix Voice · WoW Forever

[简体中文](README.zh-CN.md) · [Builds](https://github.com/DoritozX-WoW/DBM-PhoenixVoice/actions/workflows/build.yml) · [Changelog](CHANGELOG.md)

Phoenix Voice calls out a player's raid group, slot and mechanic in Mandarin. It covers selected mechanics in Barrow Deeps and Hyjal Summit. Our raid built the original version while progressing on **Umbrinoth**, the hidden ninth boss of Barrow Deeps, and has since cleared the encounter. The standalone build has been tested in simulation. Other bosses still need live testing.

## Quick start

1. Install [Deadly Boss Mods](https://github.com/DeadlyBossMods/DeadlyBossMods) and the [Forever raid module](https://github.com/DeadlyBossMods/DBM-Vanilla). Keep both enabled.
2. Use the packaged ZIP. GitHub source archives omit the assembled voice bank. Copy the inner `DBM-PhoenixVoice` folder to `Interface/AddOns`. Its TOC should sit directly inside that folder. Fully restart the client after installing or upgrading the voice bank.
3. Run `/dbmpos test` to hear two staggered callouts. Use `/dbmpos roster` before pulling to check the numbering. Slots follow the original raid roster within each group, which can differ from sorted raid frames.
4. Open `/dbm` and select a boss under the Forever raid module. Adjust individual alerts under Miscellaneous. The addon respects your DBM profile and voice selection.

Use `/dbmpos` to check status. Zero registered alerts in town is normal. Use `/dbmpos list` for other previews.

## Class names and simultaneous marks

Run `/dbmpos class on` out of combat to add class names for teammates across the current DBM profile. Run `/dbmpos test` for a priest and mage example. Use `/dbmpos class off` to restore the default. Each boss also has a checkbox under Miscellaneous. Unknown classes and personal marks omit the class.

The order shown in `/dbmpos list` determines priority within a boss. Umbrinoth calls Doom before Chaos and checks separation last. For fully readable bosses the addon batches arrivals for 75 ms, queues them by priority, preserves arrival order on ties, and drops expired marks before playback.

For protected or uncertain auras the game plays pre-registered files. Different enabled spell IDs get fixed offsets, including shorter lines for three or four IDs. A lower priority call can start late even when it triggers alone. Simultaneous targets of one spell, asynchronous triggers and external DBM sounds can still overlap.

## Umbrinoth

The addon fills in missing opener timers and an early soak warning. For 末日印记 and 混沌标记 it can announce separation once the marked player stays more than five yards from every other living raid member for 0.4 seconds. Uncertain range or aura data suppresses the follow-up. Verify positioning before dispelling.

## Test and package

With Python 3.10+ and both DBM folders installed, run the following from the repository root.

```sh
python -m pip install lupa==2.9 soundfile==0.14.0
python tests/verify.py "/path/to/Interface/AddOns"
python scripts/package.py
python tests/check_zip.py .release/DBM-PhoenixVoice-v1.1.0-forever.zip
```

Test locally before tagging. The baseline is DBM Core 12.1.30 and DBM Vanilla r846. The packager assembles the Mandarin clips from the lossless fragments in `media`. Extract the ZIP and pass the extracted addon folder as the second argument to `tests/verify.py` to exercise the installable build. GitHub Actions runs only on manual dispatch or version tags. A matching pushed tag publishes the ZIP to GitHub Releases.

## Credits

Maintained by DoritozX. Inspired by CallmeJames's WOP voice pack. This unofficial addon includes independently synthesized Mandarin clips with class names recorded using Sound. DBM, WOP and VEM recordings are distributed separately. An adapted WOP installation is optional.
