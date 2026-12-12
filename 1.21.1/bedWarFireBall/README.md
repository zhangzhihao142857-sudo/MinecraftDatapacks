# BedWarFireBall

起床战争「火球」数据包。朝视线方向发射一颗火球（Ghast 火球），爆炸会破坏地形，**爆炸产生的火焰会被 fill 立刻清掉**。

适用版本：Minecraft Java **1.21.1**（pack_format 48）。

## 用法

| 做什么 | 命令 |
| --- | --- |
| 拿 1 个火球道具 | `/function fireball:give` |
| 直接对某个玩家发一颗 | `/execute as @p at @p run function fireball:shoot` |
| 清理（关包前跑一次） | `/function fireball:uninstall` |

火球道具：**可堆叠 64**，右键（按住约 0.1 秒）发射，每次消耗 1 个。

## 合成

无序合成：**4 个火焰弹（fire_charge）→ 1 个火球**。
配方文件：`data/fireball/recipe/bw_fireball.json`。

## 实现原理

1. **朝前发射（不写三角函数）**
   把玩家朝向交给游戏自己算：`execute positioned 0.0 0.0 0.0 run summon marker ^ ^ ^1` —— 在世界原点、保持玩家朝向往前放一个 marker，它的 `Pos` 就是视线的单位向量。取出来存进 `storage fireball:dir`，再 `data modify entity <火球> power set from storage ...`。
   - 1.21.1 的火球**速度字段是 `Motion`**（3 个 double）。`power` 是“每刻加速度”，实测：只写 `power:[1,0,0]` 的火球 20 tick 后位移 **0 格**（原地不动）；写 `Motion:[1,0,0]` 的火球 20 tick 位移 **约 33 格**。所以 `shoot.mcfunction` 里 `power` 一律填 0，速度全部交给 `Motion`。
   - 改速度：把 `shoot.mcfunction` 第 ① 段的 `^ ^ ^1` 改大/改小（`^ ^ ^0.6` 更慢，`^ ^ ^2` 更快）。
   - 因为要用世界原点当参照点，`load` 里对主世界/下界/末地各做了 `forceload add 0 0`（每个维度 1 个区块），`uninstall` 会撤销。
2. **爆炸威力**：`ExplosionPower:1b`（原版恶魂火球就是 1）。想更猛就改 `shoot.mcfunction` 里这个值。
3. **灭火**
   每颗火球身上骑着一个 marker（`fb.trail`）。火球一爆炸/消失，乘客会被弹出来，marker 就正好停在爆点。
   `tick.mcfunction` 每 tick 对比「还骑在火球上的 marker」，发现掉队的就执行：
   `fill ~-4 ~-4 ~-4 ~4 ~4 ~4 minecraft:air replace minecraft:fire`
   然后删掉 marker。只替换 `fire`，不会碰别的方块。

## 为什么道具本体是 paper

1.21.1 没有 `item_model` 组件（1.21.4 才加），也没有 `consumable` 组件（1.21.2 才加），所以：

- **右键检测**用 `minecraft:food` 组件（`nutrition:0, saturation:0, can_always_eat:true, eat_seconds:0.1`）+ `minecraft:consume_item` 进度。吃下去不回复饥饿，只是用来当“使用触发器”。
- **不能用真正的 `fire_charge` 当道具**：它右键方块时 `useOn` 会先在地上点火并消耗掉，抢在吃东西之前，空中/方块上行为不一致。用 `paper` 当载体，空挥、指方块、指实体都能稳定触发。
- 外观：`custom_model_data=1`，靠同名资源包 `bedWarFireBall-资源包` 把 `paper` 的模型 overrides 到 `item/fire_charge`，显示成火焰弹。
- 吃东西的声音：1.21.1 的 `food` 组件没有 `sound` 字段（那是 1.21.2 的 `consumable.sound`），所以只能从资源包下手——`assets/minecraft/sounds.json` 把 `entity.generic.eat`（原版是 `random/eat1~3`）和 `entity.player.burp`（`random/burp`）改成 `"sounds": []`（原版自己就有 8 处空数组，属合法写法）。代价是**整个世界所有吃东西/打嗝声都没了**。

## 资源包（材质 + 静音）怎么装

`bedWarFireBall-资源包` 是独立资源包（`pack_format` 34 = 1.21.1），和 datapack 分开放：

1. 把 `bedWarFireBall-资源包` 整个文件夹复制到 `.minecraft/resourcepacks/`（或直接压成 zip 改名 `.zip` 放进去）；
2. 游戏里 选项 → 资源包 → 启用它并移到右侧；
3. 重进世界。

内容：
```
pack.mcmeta                                  pack_format 34
assets/minecraft/models/item/paper.json      custom_model_data:1 → item/fire_charge
assets/minecraft/sounds.json                 eat / burp 事件改成空数组（静音）
```

## 结构

```
pack.mcmeta
data/minecraft/tags/function/{load,tick}.json
data/fireball/function/load.mcfunction        加载：forceload + 初始化 storage
data/fireball/function/tick.mcfunction        追踪火球 → 掉队的 marker
data/fireball/function/shoot.mcfunction       发射（算方向 + 生成火球 + 写速度）
data/fireball/function/extinguish.mcfunction  fill 灭火
data/fireball/function/give.mcfunction        发火球道具
data/fireball/function/uninstall.mcfunction   清理
data/fireball/advancement/use_fireball.json   吃掉道具 → 奖励函数 shoot
data/fireball/recipe/bw_fireball.json         4 火焰弹 → 1 火球
```

同名资源包（放在 `resourcepacks/` 里，跟数据包分开）：

```
bedWarFireBall-资源包/
pack.mcmeta                                    pack_format 34
assets/minecraft/models/item/paper.json        paper 的 custom_model_data:1 → item/fire_charge
assets/minecraft/sounds.json                   entity.generic.eat / entity.player.burp = 空数组
```

## 注意

- 火球是原版 Ghast 火球，爆炸会伤到发射者自己（和原版一样）。要免疫可以再给发射者加短抗性。
- 灭火半径是 ±4（威力 1 的爆炸点不到这么远），改 `extinguish.mcfunction` 那一行即可。

## 1.21.1 版本坑（已踩过）

- **配方的 `ingredients` 必须写对象式** `{"item": "minecraft:fire_charge"}`；直接写 `"minecraft:fire_charge"` 字符串是 **1.21.2** 之后才支持的简写。写错会整个配方解析失败，工作台里根本看不到这个合成。
- **物品谓词没有 `nbt` 字段**：1.20.5（24w09a）改名、24w11a 删除，1.21.1 只有 `items / count / components / predicates`。判断自定义数据要用 `predicates.minecraft:custom_data`。
- `food` 的 `eat_seconds` / `can_always_eat` 是 1.21.1 的写法；1.21.2 起 eating 逻辑搬到 `consumable` 组件。
- `custom_name` / `lore` 的文本组件在 1.21.1 必须是 **JSON 字符串**（`"{\"text\":\"...\"}"`）；1.21.5 起才允许直接写内联对象。