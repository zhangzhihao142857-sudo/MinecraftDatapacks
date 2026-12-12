# BedWarFireBall · 26.3 版

起床战争「火球」数据包，**面向 Minecraft Java 26.3**（`min_format/max_format = 121`，需要 Java 25 运行）。

朝视线方向发射一颗**原版恶魂火球**：会伤人、会击退，但**不破坏方块、不点火**
（`load` 时自动 `gamerule mobGriefing false`）。

> 26.3 专用版本（放在 `datapacks/26.3/` 下）。1.21.1 版在 `datapacks/1.21.1/bedWarFireBall/`，语法不通用，不要混装。

## 手感

| 项目 | 效果 |
| --- | --- |
| 外观 | 原版**火焰弹**图标（`item_model` 组件，不需要资源包） |
| 右键 | **立刻发射**，没有进食动作、没有咀嚼/打嗝声、不掉饱食度 |
| 火球 | 原版恶魂火球（`ExplosionPower:1b`）：伤人、有击退；**不破坏方块、不点火**（`mobGriefing false`） |
| 发射者 | 无额外保护：贴脸自爆会掉血，与原版火球一致 |
| 每发消耗 | 1 个 |
| 堆叠 | 64（已去掉耐久，无耐久条） |
| 合成 | 无序：4 个火焰弹 → 1 个火球 |

## 用法

| 做什么 | 命令 |
| --- | --- |
| 拿 1 个火球道具 | `/function fireball:give` |
| 直接让某个玩家发射 | `/execute as @p at @p run function fireball:shoot` |
| 清理（卸包前跑一次） | `/function fireball:uninstall` |

## 为什么载体是「诡异菌钓竿」

数据包想在**右键空挥**时收到信号，纯原版只有一条路：**钓竿类物品**的 `minecraft.used` 统计。
这是 Mojang 已知并标记为 **Won't Fix** 的特性（[MC-112991](https://bugs.mojang.com/browse/MC/issues/MC-112991)）：
拿着胡萝卜钓竿 / 诡异菌钓竿右键，即使什么都没干，`minecraft.used:minecraft.<钓竿>` 也会 +1。

普通物品（`paper`、`stick`……）右键空挥**不会**累加统计——这正是原视频要用诡异菌钓竿的原因。

所以本包：

1. 载体 = `minecraft:warped_fungus_on_a_stick`
2. `minecraft:item_model = "minecraft:fire_charge"` → 看起来就是火焰弹
3. `!minecraft:max_damage` → 删掉耐久，变成普通可堆叠物品（64 堆叠、无耐久条、不会掉耐久）
4. `custom_data = {bw_fireball:true}` → 用来和普通钓竿区分

## 触发链路

```
scoreboard objectives add fb_used minecraft.used:minecraft.warped_fungus_on_a_stick
        ↓（每 tick）
tick: @a 里 fb_used ≥ 1 的人 → as 他 / at 他 → fireball:on_use，随后 fb_used 清零
        ↓
on_use: 手里(weapon.mainhand)确实是 bw_fireball 道具？ → fireball:fire_one
        ↓
fire_one: clear 掉 1 个 → fireball:shoot
        ↓
shoot: 在世界原点量出视线单位向量 → 眼前 1 格 summon 恶魂火球 → 写 Motion
```

`on_use` 里的二次校验是必须的：同一个记分项会统计**所有**诡异菌钓竿（原版的、别的包的），
不校验就会「拿原版钓竿也能放火球」。

## 火球与灭火

```
火球 ExplosionPower:1b（原版恶魂火球威力）
  身上骑着一个 marker(fb.trail)
        ↓ 火球爆炸后乘客被弹出，marker 正好停在爆点
tick: 发现「不在火球身上」的 fb.trail → fireball:extinguish
        ↓
extinguish: fill ~-6 ~-6 ~-6 ~6 ~6 ~6 minecraft:air replace minecraft:fire
            （只命中 fire，其它方块一动不动）→ kill marker
```

灭火半径 ±6 给得比威力 1 的点火范围大一圈，避免边缘残留。

> 现在 `mobGriefing false` 已经让火球根本不点火，这段 `fill` 退化成**双保险**：
> 万一以后把 gamerule 改回 `true`，或者别的爆炸点了火，它仍然会把附近 `fire` 清掉。

### 调手感

| 想改什么 | 改哪里 |
| --- | --- |
| 火球威力（伤害/击退/破方块范围） | `shoot.mcfunction` 里 `ExplosionPower:1b` 的 `1`（原版恶魂 = 1，`2b` 更猛） |
| 火球飞行速度 | `shoot.mcfunction` 里 `^ ^ ^1` 的 `1`（1 格/tick，改 1.5 更快） |
| 发射者免疫时长 | 已删除（不再自动给抗性）；需要就自己加 `effect give @s minecraft:resistance 1 4 true` |
| 是否破坏方块 | `load.mcfunction` 里的 `gamerule mobGriefing false`，改成 `true` 即恢复原版破坏 |
| 灭火半径 | `extinguish.mcfunction` 里的 `~-6` / `~6` |
| 发射点距离 | `shoot.mcfunction` 里的 `positioned ^ ^ ^1` |

## 合成

无序合成：**4 个火焰弹 → 1 个火球**。文件：`data/fireball/recipe/bw_fireball.json`。

## 26.3 关键规格（实测确认，不是猜的）

| 项目 | 26.3 的写法 | 取证方式 |
| --- | --- | --- |
| 数据包格式 | `pack.mcmeta` 写 `"min_format": 121, "max_format": 121` | 官方内置包；写旧的 `pack_format` 会报 `Error reading pack metadata` |
| 配方 `ingredients` | **字符串式** `"minecraft:fire_charge"` | 官方 `recipe/acacia_button.json` 等 |
| 配方 `result` | `{"id": ..., "count": ..., "components": {...}}` | 官方 `recipe/suspicious_stew_from_allium.json` |
| 物品模型 | `"minecraft:item_model": "minecraft:fire_charge"`（**必须是字符串**） | 对象式会报 `Malformed 'minecraft:item_model' component: 'Not a string'` |
| 删组件 | `!minecraft:max_damage`（命令）/ `"!minecraft:max_damage": {}`（配方 JSON） | 两种写法均载入零报错 |
| 右键触发 | `minecraft.used` 统计记分项 + `if items entity @s weapon.mainhand` 二次校验 | MC-112991；`minecraftcommands` wiki《Item Click Detection》 |
| 函数 / 标签目录 | `data/<ns>/function/`、`data/minecraft/tags/function/`（仍是**单数**） | 实测 `minecraft:load` / `minecraft:tick` 正常触发 |
| 选择器 | `tag=`、`type=`、`distance=`、`scores={` 照旧 | 别把 `=` 写成 `:`，会报 `Expected value for option 'tag'` 并整个函数加载失败 |

## 实测记录（官方 26.3 服务端 + Java 25）

| 检查项 | 结果 |
| --- | --- |
| 数据包载入 | 无 `Error reading pack metadata`、无 `Failed to load`、无 `Parsing error` |
| `ExplosionPower:1b` | 靶子被打掉血、方块被炸、点火（这条记录是 `mobGriefing` 仍为默认 `true` 时测的；现在 `load` 会自动设成 `false`） |
| 灭火 | 火球炸完后爆点周围 `fire` 全部变空气，其它方块完好 |
| 发射 | 带朝向的指令源执行 `fireball:shoot` → 火球赋 `Motion` 并飞出 |

> 服务端没法自动验证的一环：**「右键空挥是否累加 `used` 统计」需要真人客户端点一下**
> （服务端没玩家就没有统计值）。进游戏拿上火球右键一下——飞出火球即成立。

## 结构

```
pack.mcmeta                                     min_format/max_format = 121
data/minecraft/tags/function/{load,tick}.json
data/fireball/function/load.mcfunction          mobGriefing false + forceload + storage 初始化 + 首次加载判定
data/fireball/function/setup.mcfunction         只跑一次：建 fb_used 记分项
data/fireball/function/tick.mcfunction          右键检测 + 追踪火球 → 掉队的 marker
data/fireball/function/on_use.mcfunction        手持校验
data/fireball/function/fire_one.mcfunction      扣 1 个 → shoot
data/fireball/function/shoot.mcfunction         发射（量视线方向 + 生成火球 + 写 Motion）
data/fireball/function/extinguish.mcfunction    爆点灭火 + 删 marker
data/fireball/function/give.mcfunction          发火球道具
data/fireball/function/uninstall.mcfunction     清理
data/fireball/recipe/bw_fireball.json           4 火焰弹 → 1 火球
```

## 注意

- 火球**不破坏方块、不点火**：靠 `load` 里的 `gamerule mobGriefing false`。这是**全局**开关，苦力怕、末影水晶、凋灵等也一起失效；不想要这个副作用就删掉那一行，改用区块保护或高抗性方块（石头/圆石抗性 6，`ExplosionPower:1` 的伤害阈值约 `res ≥ 2~4`，石头挡得住、羊毛挡不住）。
- 发射者**没有任何免疫**：贴脸自爆会掉血（与原版火球一致）。想保护自己就自己加 `effect give @s minecraft:resistance 1 4 true`（抗性 V = 100% 减伤，且不减击退）。
- 灭火只清 `fire` 方块，不碰岩浆、不碰其它方块。
- 被推的实体撞墙受伤是它自己的碰撞伤害，不算火球伤害。
- `/reload` 不会重复建 `fb_used`（`load` 用 `storage fireball:dir init` 标记了「已初始化」）。
- 骑诡异菌（strider）时右键也会累加统计 → 会放火球；介意的话可以加骑乘判定。