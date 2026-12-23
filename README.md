<img src="docs/cover.png" width="96" align="right" alt="Phoenix Voice">

# DBM Phoenix Voice · WoW Forever

[简体中文](README.zh-CN.md) · [Builds](https://github.com/DoritozX-WoW/DBM-PhoenixVoice/actions/workflows/build.yml) · [Changelog](CHANGELOG.md)

Phoenix Voice calls out a player's raid group, slot and mechanic in Mandarin. It covers selected mechanics in Barrow Deeps and Hyjal Summit. Our raid built the original version while progressing on **Umbrinoth**, the hidden ninth boss of Barrow Deeps, and has since cleared the encounter. The standalone build has been tested in simulation. Other bosses still need live testing.

## Quick start

1. Install [Deadly Boss Mods](https://github.com/DeadlyBossMods/DeadlyBossMods) and the [Forever raid module](https://github.com/DeadlyBossMods/DBM-Vanilla). Keep both enabled.
2. Copy the inner `DBM-PhoenixVoice` folder to `Interface/AddOns`. Its TOC should sit directly inside that folder. Restart the client after the first install.
3. Run `/dbmpos test` to hear two staggered callouts. Use `/dbmpos roster` before pulling to check the numbering. Slots follow the original raid roster within each group, which can differ from sorted raid frames.
4. Open `/dbm` and select a boss under the Forever raid module. Adjust individual alerts under Miscellaneous. The addon respects your DBM profile and voice selection.

Use `/dbmpos` to check status. Zero registered alerts in town is normal. Use `/dbmpos list` for other previews.

## Umbrinoth

The addon fills in missing opener timers and an early soak warning. For 末日印记 and 混沌标记 it can announce separation once the marked player stays more than five yards from every other living raid member for 0.4 seconds. Uncertain range or aura data suppresses the follow-up. Verify positioning before dispelling.

## Test and package

With Python 3.10+ and both DBM folders installed, run the following from the repository root.

```sh
python -m pip install lupa==2.9
python tests/verify.py "/path/to/Interface/AddOns"
python scripts/package.py
```

CI tests against DBM Core 12.1.30 and DBM Vanilla r846. The `distribution` artifact contains the installable ZIP. A matching version tag such as `v1.0.0` publishes a GitHub Release after the same commit has passed the main branch build.

## Credits

Maintained by DoritozX. Inspired by CallmeJames's WOP voice pack. This unofficial addon includes independently synthesized Mandarin clips. DBM, WOP and VEM recordings are distributed separately. An adapted WOP installation is optional.
