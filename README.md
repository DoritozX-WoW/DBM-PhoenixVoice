# DBM 凤凰之翼语音增强（无限）

本机独立扩展 1.0.0-local，由 DoritozX 维护。搭配官方 Deadly Boss Mods 使用。此次验证环境为 DBM-Core 12.1.30、DBM-Raids-Forever r846，游戏接口版本 16001。

## 安装和更新

将安装包内的 DBM-PhoenixVoice 目录放到无限服 Interface/AddOns 下。保留 DBM-Core 和 DBM-Raids-Forever。首次新增目录后重新启动游戏。保留原有 DBM-VPWOP 目录即可沿用凤凰之翼原声。独立包不含官方 DBM、凤凰之翼原声和 VEM 录音。未启用本机适配版 WOP 时使用自带的中文点名音库。

官方 DBM 可单独更新。请勿再运行旧版 PositionVoice 的 Install.ps1，它会向团本模块追加文件。关闭本扩展只需在插件列表禁用 DBM - 凤凰之翼语音增强（无限）。要卸载可在退出游戏后移走 DBM-PhoenixVoice 文件夹。

## 使用

- 在 DBM 语音选项选 WOP Chinese (Forever) 使用本机适配音库。不会自动更改语音包或倒数。
- 在团队副本（无限）对应首领的杂项中设置中文点名。沿用 DBM 当前角色与专精的开关。已有 DBM 个人警报时优先保留个人警报。位置按原始团员名单逐队编号，可能与框架的职业排序不同。
- 只在深穴和海加尔山注册点名。进本时自动挂接团本模块，战斗锁定期间不重排。离群复报仅在深穴老九启用，对应标记的点名与离群复报开关都要开启。必须持续 0.4 秒确认目标距其他存活团员均超过 5 码。光环或距离不可靠时不报。
- 老九只补开场第一次技能计时，按原有样本估算 10.7、15.9、30.1 秒。开场约 8 秒预警分担。官方已提供同法术计时或特殊警报时，跳过对应补充。保留官方狂暴计时。
- 本版使用模拟环境验证，实战效果仍受客户端限制及具体配置影响。

| 命令 | 功能 |
| --- | --- |
| /dbmpos | 查看模块、音库、注册数量和老九两项开关。脱战可在城内自动加载无限团本模块。城内注册数为 0 属正常。 |
| /dbmpos test | 试听末日和混沌双点名，不依赖实战开关 |
| /dbmpos test wop | 试听凤凰之翼原声“集合分担” |
| /dbmpos test soul 2 3 | 试听二队三号被灵魂追 |
| /dbmpos roster | 脱战查看队序 |
| /dbmpos list | 列出各项提醒和试听代号 |
| /dbmpos range | 查看老九最近一次离群检测结果 |
| /dbmpos test range | 试听离群提示，不检测实际站位 |
| /dbmpos refresh | 请求刷新注册，受限时推迟到解锁后 |

## 维护

Bootstrap.lua 负责等待团本模块载入。Calls.lua 管理点名、队序及音库。Openers.lua 处理老九开场计时。Separation.lua 处理离群复报。官方副本目录及其加载清单均不需修改。

安装 Python 和带 lua51 的 lupa 后执行 python tests/verify.py "游戏的 AddOns 目录"。该测试需要当地的官方团本模块和适配版 DBM-VPWOP。可在最后附加独立插件的安装目录，用于检查实装副本。测试不会启动客户端，也不会写入游戏配置。

[Deadly Boss Mods](https://github.com/DeadlyBossMods/DeadlyBossMods) · [官方团本模块](https://github.com/DeadlyBossMods/DBM-Vanilla) · [VEM](https://github.com/DeadlyBossMods/DBM-Voicepack-VEM)。WOP 语音包原作者 CallmeJames。队序及离群音频为独立合成。仅供本机使用，未发布。
