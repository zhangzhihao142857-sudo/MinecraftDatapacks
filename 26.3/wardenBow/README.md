# 监守者之弓 · wardenBow

Minecraft Java **26.3**（数据包格式 `121`，`min_format`/`max_format`）数据包；`1.21.1` 版本另存于 `datapacks/1.21.1/wardenBow`。回响碎片 ×8 + 弓 ×1 合成「监守者之弓」，**必须搭配「回响之箭」**；射出的回响之箭会在半途消散，改为从玩家眼睛沿该方向打出一道监守者声波。

## 一、两个配方

### 监守者之弓

```
回响碎片 回响碎片 回响碎片
回响碎片   弓    回响碎片
回响碎片 回响碎片 回响碎片
```

产物 `minecraft:bow`：

| 组件 | 值 | 作用 |
| --- | --- | --- |
| `minecraft:item_name` | `{"text":"监守者之弓","color":"aqua"}` | 淡蓝色名字 |
| `minecraft:enchantment_glint_override` | `true` | 附魔光效 |
| `minecraft:lore` | 三行说明，末行「我讨厌耐久...」 | 物品描述 + 封印自述 |
| `minecraft:custom_data` | `{warden_bow:true}` | 身份标记 |

### 回响之箭（4 支/次）

把原版箭配方的**燧石换成回响碎片**：

```
回响碎片
  木棍
  羽毛
```

产物 `minecraft:spectral_arrow`（光灵箭为基材，原因见第四节）：

| 组件 | 值 |
| --- | --- |
| `minecraft:item_name` | `{"text":"回响之箭","color":"aqua"}` |
| `minecraft:lore` | 两行说明 |
| `minecraft:enchantment_glint_override` | `true` |
| `minecraft:custom_data` | `{warden_arrow:true}` |

## 二、射箭检测（不含任何 tick 轮询）

成就 `warden_bow:detect_shot`：

```json
"trigger": "minecraft:item_durability_changed",
"conditions": {
  "item": { "items": "minecraft:bow",
            "components": { "minecraft:custom_data": { "warden_bow": true } } },
  "delta": -1
}
```

弓每射一箭耐久 -1，所以它**恰好**在"射出"那一 tick 触发一次，频率 = 射击频率。奖励函数第一行 `advancement revoke` 重新上膛。

## 三、判定"这一箭是不是回响之箭"

关键事实：`BowItem.releaseUsing` 里是**先 `addFreshEntity(arrow)`，再 `hurtAndBreak(1, ...)`**，所以成就触发时箭一定已经存在于世界里，而且位置要到 tick 末才更新 —— 就在玩家眼睛旁边。于是：

```
@e[type=#minecraft:arrows,distance=..4,sort=nearest,limit=1]   → 打上 wb_arrow
if data entity @s item.components."minecraft:custom_data".warden_arrow  → 打上 wb_echo
```

箭类弹射物自 23w43a 起带 `item` 标签，内容就是**射出去的那份物品堆叠（含完整 components）**，所以这条判断是精确的；不能改看玩家背包，因为弹药在射出的瞬间就被扣掉了。

三条分支：

| 情况 | 结果 |
| --- | --- |
| 抓到箭且是回响之箭 | 删箭 → 按箭的真实朝向放声波 |
| 抓到箭但不是回响之箭 | 什么都不做，箭照常飞，actionbar 提示 + 低音 |
| 一支箭都没抓到（理论上不可能） | 用玩家相机角度兜底发射，**不再校验箭种** |

方向与向量记录：

1. **方向直接用玩家自己的 yaw/pitch**。这不是近似：`BowItem.releaseUsing` 里箭就是用
   `shootFromRotation(player, player.getXRot(), player.getYRot(), ...)` 射出的，
   发射瞬间「玩家朝向」与「箭的朝向」逐位相同。少一个 marker 中转，就少一个静默失效点。
2. `execute store result score #wb_vx wb.vec run data get entity @s Motion[0] 1000` ——
   `store result` + 缩放 1000 记录速度向量（3 个分量都记），用于调试核对。
3. `kill` 掉箭。
4. `launch` 里把源坐标定到眼睛：
   `execute at @s anchored eyes positioned ^ ^ ^0 anchored feet run function warden_bow:core/wave`；
   `anchored` 只对局部坐标（`^ ^ ^`）生效，而 `positioned ~ ~ ~` 取的是"当前坐标"——`at @s` 已经把它设成脚底，
   于是 `anchored eyes` 被完全吃掉，声波从脚下出发；必须用 `^ ^ ^0` 取眼睛位置。末尾的 `anchored feet` 用来抵消
   锚点偏移在下一次 `positioned` 时被重复叠加（MC-124140）。
   `wave` 递归时用 `positioned ^ ^ ^1` 让坐标自己往前走，**不依赖任何实体**
   （旧版靠 marker 的 `tp @s ^ ^ ^1` 推进，一旦那一步静默失败，24 次采样就全叠在同一个坐标上，
   表现为「只有脚下有一团、没有柱体」）。

## 四、为什么回响之箭用 `spectral_arrow` 当基材

原版无限附魔的判定是 **`flag && ammo.is(Items.ARROW)`** —— 只有"普通箭"才被复制，**药箭、光灵箭照常消耗**。所以：

- 若基材用 `minecraft:arrow`，即使加了 `custom_data`，`is(Items.ARROW)` 依然为真 → **无限会把回响之箭白送**；
- 用 `minecraft:spectral_arrow` 当基材，`is(Items.ARROW)` 为假 → 无限对它无效，**射一箭必消耗一支**，正是想要的"药箭待遇"；
- 而 `spectral_arrow` 本来就在 `#minecraft:arrows` 物品标签里，**不需要改任何标签**就能被弓当弹药，也不会连累其它物品变成可射。

> 关于 `consume_item`：它只在玩家**吃完/喝完**（`finishUsingItem` → 消耗品完成）时触发，和"箭被当弹药消耗"是两件完全不同的事，无法用来检测射箭。另外 1.21.1 **没有 `minecraft:consumable` 组件**（那是 1.21.2 才拆出来的，1.21.1 里对应 `minecraft:food`）。因此这里不挂任何食用组件 —— 挂了反而会让玩家能"吃箭"。

## 五、声波结算

每格采样点：

- **伤害**：`execute at @s positioned ~-0.6 ~-2.0 ~-0.6 as @e[…dx=1.2,dy=3.0,dz=1.2] if data entity @s Health run damage @s 8 minecraft:sonic_boom by <发射者>`
  - `/damage` 的 `<target>` **只接受单一数量选择器**，直接写 `@e[…]` 会解析失败，所以用 `execute as` 逐个执行；
  - `if data entity @s Health` 先滤掉物品 / 经验球 / 箭 / marker，否则会对它们报「没有实体受到伤害」；
  - **不用 `distance` 而用 `dx/dy/dz`**：`distance` 量的是实体坐标（脚部）到采样点的距离，声波沿玩家视线（眼睛高度 ≈1.62）飞行，
    站在地面的生物脚部正好比声波低 1.6~1.65 格，`distance=..1.6` 卡在临界值上几乎打不中；
    `dx/dy/dz` 是「碰撞箱与盒子相交」，高矮都能命中；
  - 盒子以采样点为中心，水平 ±0.6、垂直 −2.0 ~ +1.0，即 `positioned ~-0.6 ~-2.0 ~-0.6` + `dx=1.2 dy=3.0 dz=1.2`；
  - `sonic_boom` 在 `#minecraft:bypasses_armor` 与 `#minecraft:bypasses_enchantments` 里（无视护甲、附魔、保护），
    但**不在** `#minecraft:bypasses_cooldown` 里，所以同 tick 的多次采样会被受击无敌帧吃掉，不会叠倍伤害。
- **柱体粒子**：`sonic_boom` 是 16 帧的环形扩散动画，单点只有一个小环；原版监守者那条长柱就是沿轴线大量铺这个粒子叠出来的。
  这里每格铺 2 个（采样点 + `^ ^ ^0.5` 半格处），24 格共 48 个；再每格 1 个 `sculk_soul` 做底光。
- **脉冲**：每 `#wb_three` 格补一个 `shriek{delay:0}` + 一撮散开的 `sonic_boom`。
  注意 `shriek` 是**带粒子选项**的粒子，必须写大括号（`minecraft:shriek{delay:<刻>}`），漏掉会整文件加载失败；
  `sculk_soul` / `sonic_boom` 是简单粒子，不需要选项。
- 起点播 `entity.warden.sonic_boom`。

和原版监守者一样，声波**穿墙**，这是有意的。

### 谁被这一道声波打？——必须排除非生物实体

这是「被声波杀死的实体没有掉落物」的真正原因，与击杀者归属无关。

声波在同一 tick 内连打 24 个采样点。生物在第 k 格被击杀后，战利品在它脚下原地生成，而第 k+1 格起的采样点正好还在原地——**刚掉出来的物品实体和经验球被自己这一发的余波轰掉**。

为什么之前用 `if data entity @s Health` 挡不住：**物品实体（ItemEntity）本身就带 `Health:5`**（旧版留下的字段，用来让爆炸/火销毁掉落物），经验球同理。实测日志就是铁证：

```
[WB] 攻击者 = SkyPigKing → 目标 = 皮革   HP = 5
[WB]     剩余 HP = -3
[WB] 攻击者 = SkyPigKing → 目标 = 生牛肉 HP = 5
[WB]     剩余 HP = -3
[WB] 攻击者 = SkyPigKing → 目标 = 经验球 HP = 5
[WB]     剩余 HP = -3
```

`5 - 8 = -3`，三个全是 5 点血，全被销毁。而 `item` 实体在 1.21.1 的类里确实带 `Health` 键（`PickupDelay` 与 `Health` 出现在同一个类中），所以按 `Health` 存在与否筛选是无效判据。

过滤靠实体类型标签，清单在 `data/warden_bow/tags/entity_type/not_living.json`，`wave_point` 只写 `type=!#warden_bow:not_living`：

```mcfunction
execute positioned ~-0.6 ~-2.0 ~-0.6 as @e[type=!#warden_bow:not_living,tag=!wb_shooter,dx=1.2,dy=3.0,dz=1.2] if data entity @s Health run function warden_bow:core/strike
```

标签里已包含 `#minecraft:arrows`、`#minecraft:impact_projectiles`、`item`、`experience_orb`、展示实体、船与矿车的单 id 变体、`armor_stand`、`marker`、`falling_block`、`tnt` 等。要加要删只改那一个 JSON，选择器不用动。

已知未覆盖：**船的具体变体（`oak_boat` / `oak_chest_boat` 等）没有列进去**——它们的 id 是由木材类型拼出来的，不在实体注册表类里作为字面量出现，硬写有写错 id 导致整份标签加载失败的风险。若有需要，按「木材名 + `_boat` / `_chest_boat`」补进 `not_living.json`。

### 发射者标记的存活期（掉落归属的关键）

伤害写成 `by @a[tag=wb_shooter,limit=1]`，`by` 的目标必须在**死亡结算那一刻**还能被解析到。原版掉落里，基础池无条件掉，但下面三类全都挂在击杀者上：

| 掉落 | 依赖 | 丢掉 tag 的后果 |
| --- | --- | --- |
| `killed_by_player` 池（僵尸的铁锭/胡萝卜/土豆等） | `last_damage_player` | 不出 |
| `dropEquipment`（装备、手持物） | 玩家最后一击 | 不出 |
| `dropExperience` | `source.getEntity()` | 不掉经验 |

所以 `core/launch.mcfunction` 末尾是同步的 `tag @s remove wb_shooter`，不带任何 `schedule`。

波是纯同步递归（24 次采样全在同一刻跑完），伤害与死亡结算都在函数返回之前结束，所以同步移除是正确的时机，不需要时延。

### 两处保证「选得到、且选对人」

**① 唯一性：先全摘，再挂自己。** `launch` 里 tag 的挂法是

```mcfunction
tag @a remove wb_shooter
tag @s add wb_shooter
```

只写 `tag @s add` 的话，若上一发的标记因为任何原因残留，就会出现「两个玩家同时带 tag」，`@a[tag=wb_shooter,limit=1]` 取的是实体列表顺序的第一位，不一定是当前射手——掉落会记到错的人头上。先全摘再挂，任何时刻这个 tag 只属于一个人，`limit=1` 才真正等价于「就是这一发的人」。

**② `by` 永不解析失败。** 候选实体的挑选在 `wave_point`，真正的结算挪到 `core/strike`：

```mcfunction
# wave_point：只挑人
execute positioned … as @e[type=!#warden_bow:not_living,…] if data entity @s Health run function warden_bow:core/strike

# core/strike：两条互斥的 damage
execute if entity @a[tag=wb_shooter] run damage @s 8 minecraft:sonic_boom by @a[tag=wb_shooter,limit=1]
execute unless entity @a[tag=wb_shooter] run damage @s 8 minecraft:sonic_boom
```

正常走第一行，记玩家为击杀者；万一是第二种情况（发射者中途退出、`/reload` 打断递归、别的数据包抢删了 tag），退回第二行——**宁可这一发没有击杀者，也不要整条 `damage` 解析失败连伤害都不造成**。两行互斥，不会双倍伤害。

拆成独立函数的理由：命中盒选择器、伤害值、`by` 归属、调试打印这四件事必须同时看同一个 `@s`，放在一处才不会出现「改了盒子漏改 `by`」。同时调试输出也能天然拿到「这一发打的是谁」。

`uninstall` 里保留 `tag @a remove wb_shooter`，卸载时不会留下悬挂标记。

## 六、可调参数（`function/load.mcfunction`）

| 分数 | 默认 | 含义 |
| --- | --- | --- |
| `#wb_range` | 24 | 声波射程（格）＝递归次数 |
| `#wb_three` | 3 | 大粒子间隔 |
| `#wb_max` | 384 | 弓的最大耐久（1.21.1 弓固定 384） |
| `#wb_k` | 1000 | 耐久比例换算系数（千分） |
| `#wb_debug` | 0 | 命中调试打印开关（1 开 / 0 关） |

伤害值写死在 `core/wave_point.mcfunction`（`/damage` 不吃变量），改 `8` 即可（原版监守者音波是 `10`，且同样无视护甲）。

## 七、防耐久附魔（三层防线）

`item_durability_changed` 的机制决定了：**附魔「耐久」会让触发器漏掉一部分箭**。原版 `ItemStack.hurt` 里 `amount` 被耐久折算成 0 时直接 `return`，函数末尾的 `trigger` 根本走不到（耐久 I/II/III 的空放率分别 50%/33%/25%）。所以不是修触发器，而是从获取端堵死。

**第一层：配方不给附魔入口**

`recipe/warden_bow.json` 的 result 里写了 `"minecraft:repair_cost": 100`，铁砧上动这把弓的基础经验惩罚直接 100 级，生存模式基本不可能靠铁砧把耐久砸上去（也顺便让铁砧修复这条路废掉，避免绕过耐久追踪）。

**第二层：附魔台（预埋封印）**

Wiki 的机制写得很死：附魔台**只能给没有魔咒的物品附魔**（"可以为任何有附魔能力且没有魔咒的物品进行附魔"）。所以反过来利用它——弓在一出厂就带着一个魔咒，附魔台自然拒绝它。

用的就是 `minecraft:protection: 1`：一条合法的、对弓完全无效果的魔咒（`protection.json` 的 `slots` 是 `["armor"]`，拿在手上不产生任何 `damage_protection`）。为了让玩家看不见这行，用 `minecraft:enchantments` 组件自己的 `show_in_tooltip`：

```json
"minecraft:enchantments": {
  "levels": { "minecraft:protection": 1 },
  "show_in_tooltip": false
}
```

**1.21.1 没有 `minecraft:tooltip_display` 组件**（那是 1.21.5 才引入的），也没有 `hidden_components`。1.21.1 的隐藏粒度是"组件自带开关"：`ItemEnchantments` 这个 record 自身就有 `levels` 和 `show_in_tooltip` 两个字段（`optionalFieldOf(show_in_tooltip)`，默认 `true`），`toggle_tooltips` 这个 item modifier 函数翻的就是它。所以 `show_in_tooltip: false` 是这一版唯一能做到"只藏魔咒、保留 name 与 lore"的办法——`hide_additional_tooltip` 会把 lore 一起吞掉，`hide_tooltip` 连名字都不显示。

副作用：封印是可被剥离的。把它丢进砂轮/磨石，`protection` 会被清掉，附魔台又能用了。这就是第三层加第二条判据（`seal_stripped`）的原因。

封印在 lore 末行留了句自述「我讨厌耐久...」（`dark_purple`，正好是魔咒的颜色），玩家看到一个看不见魔咒、却明确表态讨厌耐久的弓，比看到一行凭空出现的「保护 I」合理。

**第三层：`inventory_changed` 检测 + 整份重建**

```
advancement/detect_tamper.json   触发：背包里的弓满足任一判据（requirements 里 OR 成一组）
        ├ unbreaking_tampered  带耐久附魔 >= 1
        └ seal_stripped        protection 封印没了（levels 的 max 为 0，缺失按 0 判）
        ↓ rewards.function
core/rebuild.mcfunction          扫 0~35 以及副手(-106b→container.40) 共 37 槽
        ↓ 每槽四步
  1  data get ...components."minecraft:damage"   store result → #wb_dmg
  2  core/tamper_frac.mcfunction                  #wb_frac = (384-D)*1000/384
  3  item replace entity @s container.N with <模板弓>
  4  item modify entity @s container.N warden_bow:restore_wear
```

`restore_wear.json` 用 `minecraft:set_damage` + 存储数值提供器（`storage: warden_bow:wear`，比例由 `tamper_frac` 写入）。因为 `set_damage` 收的是**剩余耐久比例**，`tamper_frac` 里做了一次反算。整数截断在这里是无害的：D=4 时 `380*1000/384 = 989`，回填后 `damage` 仍是 4。

几个要点：

- **为什么整份重建而不是删组件**：1.21.1 没有「删除单个组件」的声明式手段（`set_components` 只能整体覆盖），重建反而顺带清掉 `unbreakable` —— 那个比耐久附魔更致命，会让物品永久不再掉耐久、触发器 100% 失效。
- **循环自终止**：重建出的物品带 `protection:1`、不带耐久附魔，两条判据都不再成立，不会二次触发。但成就必须 `revoke`，否则同一玩家只会进一次函数。
- **1.21.1 没有 `execute if items`**（1.21.2 才加），所以只能逐槽 `if data` 探测，37 槽 ×4 行 = 148 行，由脚本生成，不要手改。
- 玩家槽位编号：`Inventory` 的 `Slot` 与 `/item` 的 `container.N` 在 0~35 一致；副手 NBT 是 `-106b`，对应 `container.40`。

## 八、已知限制

- **创造模式不触发**：创造不掉耐久，`item_durability_changed` 不点火。当前按你的要求只完善生存/冒险。
- 附**耐久Ⅲ**的那一箭若被折算成 0 伤害则不放波；正常玩法里这条已被第七节的三层防线堵住（拿到带耐久的弓会被立即重建清空）。
- **附魔台已被封印**：弓自带隐藏的 `protection:1`，附魔台拒绝它。绕过手段只剩砂轮/磨石剥离封印——那一瞬会被 `seal_stripped` 抓回并重建。`/give` 直接塞带耐久的弓同样会被 `unbreaking_tampered` 清。`unbreakable` 组件同理。
- **封印会出现在 `/data get` 里**：`show_in_tooltip` 只管客户端渲染，数据层仍可见。这不是安全边界，只是体验层。
- **创造性玩家仍能绕过**：`/item replace` 换成别的 `custom_data`、或直接把本数据包卸载。这是数据包不是反作弊。
- **弹药选取是原版的"背包靠前的先射"规则**：同时带普通箭和回响之箭时，如果普通箭在更靠前的槽位，弓会先射普通箭（不触发）。只带回响之箭，或把它放到更前面的槽位。
- 用普通弓射回响之箭：不触发声波，按原版光灵箭生效（命中给发光）。
- 用**已附魔的弓**去合成监守者之弓会丢附魔（1.21.1 的 `crafting_shaped` 不能复制输入组件）。
- 重建会**重置**该物品上一切非白名单组件（自定义名、lore、附魔全部回模板状态），只保 `damage`。

## 九、目录

```
wardenBow/
├── pack.mcmeta
└── data/
    ├── minecraft/tags/function/load.json      → warden_bow:load
    └── warden_bow/
        ├── recipe/warden_bow.json             监守者之弓
        ├── recipe/warden_arrow.json           回响之箭 ×4
        ├── advancement/detect_shot.json       射箭触发器
        ├── advancement/detect_tamper.json     耐久附魔检测
        ├── item_modifier/restore_wear.json    set_damage 回填耐久
        ├── tags/entity_type/not_living.json   声波不打的非生物清单
        └── function/
            ├── load.mcfunction                初始化
            ├── on_shot.mcfunction             触发回调（撤销成就）
            ├── uninstall.mcfunction           手动清理
            └── core/
                ├── fire.mcfunction            找箭 / 验箭种 / 分流
                ├── fire_arrow.mcfunction      回响之箭：方向 + store 记录向量 + 删箭
                ├── wrong_arrow.mcfunction     用错箭：不触发 + 提示
                ├── fire_camera.mcfunction     抓不到箭时的相机兜底
                ├── launch.mcfunction          音效 + 发射
                ├── wave.mcfunction            递归推进
                ├── wave_point.mcfunction      单点挑候选实体 + 粒子
                ├── strike.mcfunction          命中结算：by 归属 + 调试打印
                ├── rebuild.mcfunction         37 槽扫描 + 重建（脚本生成）
                └── tamper_frac.mcfunction     damage → 耐久比例
```

## 十、调试

```mcfunction
# 弓
/give @s minecraft:bow[minecraft:custom_data={warden_bow:true},minecraft:item_name='{"text":"监守者之弓","color":"aqua"}',minecraft:enchantment_glint_override=true]
# 箭 ×64（一次给一整组，注意 count 上限 64）
/give @s minecraft:spectral_arrow[minecraft:custom_data={warden_arrow:true},minecraft:item_name='{"text":"回响之箭","color":"aqua"}',minecraft:enchantment_glint_override=true] 64
# 看记录的向量
/scoreboard players get #wb_vx wb.vec
# 检查箭身上带的物品
/data get entity @e[type=#minecraft:arrows,limit=1] item
/function warden_bow:uninstall
```

### 调试打印：#wb_debug 三级

`#wb_debug` 在 `load.mcfunction` 里设置，**默认 0（关闭）**。需要看日志时手动开，`/reload` 会重置回关闭。

```mcfunction
/scoreboard players set #wb_debug wb.vec 0     # 关（默认）
/scoreboard players set #wb_debug wb.vec 1     # 只打印命中
/scoreboard players set #wb_debug wb.vec 2     # 全链路：① 触发器 ② 分支 ③ 发射 → 命中
```

改等级不需要 `/reload`；但 `/reload` 会把等级重置回 `load` 里写死的 0（关闭）——重载后想继续看日志，需要重新 `set` 一次。

```mcfunction
/scoreboard players get #wb_debug wb.vec
```

返回 `0` 就是关着，`1` 或 `2` 才有打印；返回「未设置」说明 `load` 没跑（`data/minecraft/tags/function/load.json` 被挡或数据包未被识别）。

**等级 1** 每次命中输出两行：

```
[WB] 攻击者 = 你的名字  →  目标 = Zombie  HP = 20
[WB]     剩余 HP = 12
```

第二行若显示「目标已被击杀」，说明 `damage` 生效且实体已移除。若攻击者显示为红色 `<无 wb_shooter>`，说明这一发走的是无击杀者分支——掉落丢失的现场，先查 `tag` 被谁摘掉了。

**等级 2** 在命中行之前多输出三行，用来定位断点：

```
[WB] ① 触发器命中：监守者之弓耐久 -1
[WB] ② 分支：回响之箭 → 删箭并发声波
[WB] ③ 发射：从眼睛出发，射程 24 格
```

- ① 不出现 → 触发器没点火（弓不是本包产出的、耐久附魔把这一箭折成 0、创造模式不掉耐久）
- ① 有 ② 没有 → `core/fire` 分支判断异常，看 ② 打印的是哪一条
- ② 有 ③ 没有 → `fire_arrow` 到 `launch` 之间断了
- ①②③ 都有但没有命中行 → 声波发出去了但没打到生物（瞄准点太高或太偏），不是代码问题

打印只用 `selector` 与 `score` 组件：`{"selector":"@s"}` 取实体显示名，血量由 `execute store result score` 从 `data get entity @s Health` 取进 `#wb_hp` 后用 `{"score":{...}}` 显示。**故意不用 `nbt` 组件**——nbt 组件一旦解析失败会连累整条 `tellraw`，表现就是「一条都看不到」，调试信息的可靠性不该押在单条命令上。血量按 `data get` 的返回值取整。

验证三层防线：

```mcfunction
# 1) 铁砧惩罚：把弓放进铁砧，右侧修复费用应显示 100 级左右
# 2) 附魔台（封印）：把弓放上附魔台，右侧应完全不生成选项；手上也不应出现「保护 I」字样
/data get entity @s Inventory[{Slot:0b}].components."minecraft:enchantments"
#    预期：{levels:{"minecraft:protection":1},show_in_tooltip:0b}

# 3) 砂轮剥离封印 → 应立刻被重建，封印回来
#    （把弓放进砂轮，取回后看上面那条命令，protection 应重新出现且 damage 不变）

# 4) 手工造一只带耐久的脏弓，直接验证重建 + 耐久回填
/item replace entity @s hotbar.0 with minecraft:bow[minecraft:custom_data={warden_bow:true},minecraft:enchantments={levels:{"minecraft:unbreaking":3}},minecraft:damage=137]
# 预期：unbreaking 消失、protection 回来、damage 仍为 137（247*1000/384=643 → 0.643*384≈247）
```

看单槽换算过程：

```mcfunction
/scoreboard players get #wb_dmg wb.vec
/scoreboard players get #wb_frac wb.vec
```

验证「执行者到底是不是玩家」——把下面两行临时贴在 `core/launch.mcfunction` 的最顶部：

```mcfunction
tellraw @a [{"text":"launch executor = "},{"selector":"@s"}]
tellraw @a [{"text":"launch pos = "},{"text":"~ ~ ~","color":"gray"}]
```

`@s` 会被解析成实体名。如果显示的不是射手本人，说明调用链被外部的 `execute as` 改过（例如从命令方块调 `launch`）；正常射箭流程下这里的 `@s` 一定是玩家——`execute` 的子命令只改上下文的一项，`run function` 是继承当前命令源，不会重置执行者。

`launch` 顶部已有断言 `execute unless entity @s[type=minecraft:player] run return fail`：一旦执行者不是玩家，整个函数立刻中止，而不是把 `wb_shooter` 打到错误实体上。

## 十一、从 1.21.1 迁到 26.3 改了什么

| # | 文件 | 1.21.1 写法 | 26.3 写法 | 原因 |
| --- | --- | --- | --- | --- |
| 1 | `pack.mcmeta` | `"pack_format": 48` | `"min_format": 121,"max_format": 121` | 26.3 的 121 是新的整数区间写法，旧字段仍能读但已标记 deprecated |
| 2 | `recipe/*.json` 的 `key` | `{"item": "minecraft:echo_shard"}` | `"minecraft:echo_shard"` | `Ingredient` 现在只持有 `HolderSet`（`RegistryCodecs.holderSet`），对象式 `item`/`tag` 已取消，只收字符串、`#tag` 或列表 |
| 3 | `recipe/warden_bow.json` 的附魔 | `{"levels":{"minecraft:protection":1},"show_in_tooltip":false}` | `{"minecraft:protection": 1}` + `minecraft:tooltip_display` | `enchantments` 组件改成"附魔→等级"的裸 map；隐藏提示改由 `tooltip_display` 的 `hidden_components` 负责 |
| 4 | `item_modifier/restore_wear.json` | `damage: {type: minecraft:score, ...}` | `damage: {type: minecraft:storage, storage: "warden_bow:wear", path: "frac"}` | `set_damage.damage` 的类型从 `NumberProvider` 换成 `ContextFloatProvider`，其中没有 score，只保留 storage / constant / 四则 / 三角函数等 |
| 5 | `function/core/tamper_frac.mcfunction` | 只算 `#wb_frac` 计分板 | 末尾多一行 `execute store result storage warden_bow:wear frac float 0.001 run scoreboard players get #wb_frac wb.vec` | 上一条的替代品：比例必须先落进命令存储，`set_damage` 才能读到 |
| 6 | `function/core/rebuild.mcfunction` | 37 条 `item replace` 里的附魔组件同上 | 同步改成 map + `tooltip_display` | 重建时若不改，`item replace` 会整条解析失败，被封印的弓不会被重建 |
| 7 | `item_modifier/restore_wear.json` 的派发键 | `"function": "minecraft:set_damage"` | `"type": "minecraft:set_damage"` | 26.3 的 `LootItemFunctions.TYPED_CODEC` 走的是 `Codec.dispatch(Function, Function)` 两参数重载，该重载固定用 `"type"` 作键；继续写 `function` 会报 `No key type in MapLike[...]`，整个 `minecraft:item_modifier` 注册表加载失败 |
| 8 | 文本组件（两个配方的 item_name/lore、ebuild 的模板弓） | '{\"text\":\"监守者之弓\",...}'（字符串里塞 JSON） | 真对象：{\"text\":\"监守者之弓\",\"color\":\"aqua\"} / SNBT {text:\"监守者之弓\",color:\"aqua\"} | 26.3 的组件编解码把字符串直接当成字面文本，不再二次解析 JSON；继续写字符串就会把 {\"text\":...} 原样显示在名字/描述里 |

没变的：`item_durability_changed` 的 `item`/`delta`、`inventory_changed` 的 `items`、`ItemPredicate` 的 `items`/`components`/`predicates`（26.3 只是把后两者收进 `DataComponentMatchers`，但该 MapCodec 是 inline 的，JSON 仍是平铺）、`damage` 命令、`particle`（含 `shriek{delay:0}`）、`item replace` 的 `container.N`、`execute store result storage`、函数标签目录 `data/minecraft/tags/function/`。

`set_damage` 的 `damage` 字段语义按字节码核对过：`damageValue = floor((1 - clamp(damage + add?1-oldRatio:0, 0, 1)) * max)`，也就是 1 = 满耐久。所以 `tamper_frac` 里算的"剩余比例"是正确方向，不用取反。


