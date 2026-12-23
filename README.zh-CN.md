<img src="docs/cover.png" width="96" align="right" alt="凤凰之翼">

# DBM 凤凰之翼语音版（无限服独立扩展）

[English](README.md) · [下载构建产物](https://github.com/DoritozX-WoW/DBM-PhoenixVoice/actions/workflows/build.yml) · [更新记录](CHANGELOG.md)

听到“二队三号中了末日印记”，治疗就知道该看谁。我们为开荒**深穴隐藏首领老九**做了这套提醒，团队已经通关。独立版做过模拟测试，其他首领的提醒还没经过实战验证。

## 安装后先做三件事

1. 装好 [DBM 核心](https://github.com/DeadlyBossMods/DeadlyBossMods) 和 [无限服团本模块](https://github.com/DeadlyBossMods/DBM-Vanilla)。把安装包里的 `DBM-PhoenixVoice` 放进 `Interface/AddOns`，确认打开这个文件夹就能看到同名的 `.toc` 文件。首次安装后重启游戏。
2. 输入 `/dbmpos test` 试听双点名。进团后用 `/dbmpos roster` 核对队序。编号按游戏原始名单在各小队内从 1 开始，按职业排序的团队框架可能显示不同。
3. 输入 `/dbm`，进入“团队副本（无限）”，在对应首领的“杂项”里勾选提醒。扩展沿用当前角色和专精的 DBM 设置，保留原有语音包与倒数选择。

只在深穴和海加尔山注册点名，城里显示 0 项属正常。战斗中调整队伍后，等脱战再核对队序。

## 深穴老九怎么听

- **开场分担**　开怪约 8 秒时预警分担。首轮三个技能的估算时间为 10.7、15.9、30.1 秒。官方已有的同技能计时或特殊警报会优先保留。
- **双点名**　末日印记和混沌标记同时出现时，语音错开播放。
- **离群复报**　同时开启对应点名和离群复报。目标离其他存活团员都超过 5 码并持续 0.4 秒后，才会提示已散开。距离或标记无法确认时会保持静默。驱散前仍要看实际站位。

![深穴老九双点名与离群提示示例](docs/guide.png)

| 命令 | 用途 |
| --- | --- |
| `/dbmpos` | 查看音库、注册数和开关，脱战时可加载团本模块 |
| `/dbmpos test soul 2 3` | 试听二队三号被灵魂追 |
| `/dbmpos list` | 查看提醒和试听代号 |
| `/dbmpos range` | 查看最近一次离群检测结果 |
| `/dbmpos test range` | 试听离群提示，跳过实地检测 |
| `/dbmpos refresh` | 请求重新注册，受限时等解锁后执行 |

## 更新与署名

官方 DBM 可单独更新。用过旧版内嵌补丁的玩家请先恢复官方团本模块，再启用独立版。卸载只需退出游戏后移走 `DBM-PhoenixVoice` 文件夹。

DoritozX 维护。语音设计参考 CallmeJames 的凤凰之翼 WOP。扩展自带 1,263 条独立合成的中文音频，无需另装语音包。官方 DBM、WOP 原声和 VEM 录音均未打包。已有适配版 WOP 的玩家可沿用原配置。
