# BedWarEgg —— 造桥蛋（Minecraft Java 26.3，数据包格式 121）

用一次「造桥蛋」，沿视线方向铺一条 **3 格宽 × 2 格长 × 1 格高**的白色羊毛桥，起点在**视线前 2 格**，共 **16 段**，每 **2 tick 推进一段**（整条约 0.5 秒铺完，总长 32 格）。

```
/function bw_egg:give      # 拿 16 个造桥蛋
/function bw_egg:debug     # 一键诊断
/function bw_egg:dbg_on    # 打开 cast 调试打印（默认关）
```

工作台：**1 鸡蛋 + 4 白色羊毛 → 4 造桥蛋**。

---

## 一、载体：带 `consumable` 的回响碎片

不用真鸡蛋。鸡蛋是投射物，只能在它飞出去之后靠统计去追，高速移动时会追不上，而且碎蛋粒子和蛋壳还会留在世界里。现在改成纯 `Item`：

```
minecraft:echo_shard[
  minecraft:item_model="minecraft:egg",           # 外观仍是鸡蛋（原版 assets/minecraft/items/egg.json）
  minecraft:custom_data={bw_egg:true},            # 唯一标识
  minecraft:consumable={consume_seconds:0.05,animation:"none",sound:"minecraft:block.wool.place",has_consume_particles:false},
  minecraft:use_cooldown={seconds:1.5,cooldown_group:"bw_egg:bridge"}
]
```

选 `echo_shard` 是因为 26.3 里没有 `EchoShardItem`，它是纯 `Item`——只有没被重写 `use` 的物品才会走 `Item.use` 里的 `Consumable` 分支。**完全不生成实体**，所以没有“要杀蛋”这回事。

`use_cooldown` 只在 `ItemStack.finishUsingItem → applyAfterUseComponentSideEffects` 生效，而消耗品正好走 `finishUsingItem`，于是白拿了**原版热键栏冷却条**；冷却期由 `ServerPlayerGameMode.useItem` 里的 `ItemCooldowns.isOnCooldown` 原生拦截，右键既不消费也不触发。

---

## 二、触发：进度触发器（零延迟、不轮询）

`data/bw_egg/advancement/consume_bridge.json`：

```json
{
  "criteria": {
    "consume": {
      "trigger": "minecraft:consume_item",
      "conditions": { "item": { "items": "minecraft:echo_shard" } }
    }
  },
  "rewards": { "function": "bw_egg:cast" }
}
```

`Consumable.onConsume` 内部顺序是 `awardStat(ITEM_USED)` → `CriteriaTriggers.CONSUME_ITEM.trigger(...)`，所以进度在这一刻**同步触发**，奖励函数直接以玩家为执行者、按玩家当下的坐标和朝向跑 `cast`。

`cast` 是入口：清场 → `function bw_egg:cast_body` 同步建桥 → `advancement revoke @s only bw_egg:consume_bridge`。**不要加 `schedule` 延迟**：`schedule` 以服务器身份执行，`@s` 不再是玩家、`~ ~ ~` 是 0 0 0，必须靠 tag 找回玩家，一旦找回环节出问题就会出现旧桥没清干净、新桥在其上再铺一层的“双层桥”。同步执行时坐标朝向都是出手瞬间的值，最稳。冷却期由原版 `use_cooldown` 拦在 `ServerPlayerGameMode.useItem`，根本不进 `onConsume`，所以“非冷却期右键必生成”是原版保证的，不靠脚本猜。

早期版本用的是 `minecraft.used:<item>` 统计差值轮询，需要 `bw_seen` 记忆上一 tick 的值，快速移动时偶发对不上；进度触发器把整条轮询链删掉了。

---

## 三、结构：先串 16 段，再按序号填

**① 出手算一次方向**（`cast`）

眼睛 `~ ~ ~` 与视线前 `^ ^ ^2` 各 summon 一个临时 marker，两点 `Pos` 差（千分位整数）取绝对值：

- `|dy|` 大于两个水平分量 → `bw_ax = 2`（近乎竖直），此时第 0 段整体上抬 1 格，避免柱子从自己脚下起步把自己顶出去触发服务端位置纠正
- 否则 `|dx| >= |dz|` → `1`（沿 X），其余 `0`（沿 Z）

只算这一次，之后转头不影响已有桥。

**② 一次串出 16 段**（`chain`，递归到 `bw_idx = 15`）

每层在父段前方 `^ ^ ^2` summon 下一段，抄 `Rotation / bw_ax / bw_cid`，序号 +1。

> 关键：`chain` 开头必须 `tag @s remove bw.new`。父段若还挂着 `bw.new`，`@e[tag=bw.new,sort=nearest,limit=1]` 会选中父段自己（距离 0），序号全部写错、`bw.front` 一个都打不上，表现为“段数一直累加、路不生成”。

第 0 段是 `execute at @s anchored eyes positioned ^ ^ ^2 run summon` —— **落在视线前 2 格**，所以桥不会从脚底开始。

**③ 按序号推进**（`pace` → `step` → `seg` → `build`）

- `pace`：前沿每 tick 减 `bw_cd`，减到 0 交给 `step`
- `step`：重置 `bw_cd = 2`；`bw_idx >= 15` 调 `finish`；否则在 **距离 1.5~2.5** 的最近 `bw.seg` 里挑 `bw_idx = 自己 + 1` 那段，填充并设为新前沿，然后 `kill @s`
- `seg`：`fill` 一格 → 播拾取音效 → `tag @s add bw.front`
- `finish` → `sweep`：清掉全部残留段标记，并摘掉投掷者身上的 `bw_owner`

同一时刻全局只允许一条桥：`cast` 第一步 `kill @e[tag=bw.seg]` 抹掉上一轮没走完的路径标记（已铺的羊毛不动），`step` 选下一段时还要比对 `bw_cid` 与 `bw_idx` 双条件，绝不跨桥串段。一条桥同时只存活 1 个段标记，用完即删。

**④ 填充形状**（`build`）

| `bw_ax` | 朝向 | fill |
|---|---|---|
| 1 | 沿 X | `fill ~ ~ ~-1 ~1 ~ ~1` → X 长 2、Z 宽 3、Y 高 1 |
| 0 | 沿 Z | `fill ~-1 ~ ~ ~1 ~ ~1` → Z 长 2、X 宽 3、Y 高 1 |
| 2 | 竖直 | `fill ~-1 ~ ~-1 ~1 ~1 ~1` → 横截面 3×3、2 格高 |

竖直分支不能用 3×2×1 字面形状，否则柱子只有 1 格厚立不住；它的第 0 段还会额外上抬 1 格（`positioned ~ ~1 ~`），因为 `ServerPlayer.teleport` 会调用 `stopUsingItem`，柱子从脚下起会把玩家挤进实心格。段间距 2 格、每段铺 2 格，正反向都首尾相接；所有 `fill` 带 `replace #minecraft:replaceable`，撞实心方块自然留空。

**⑤ 音效跟在投掷者身上**

`cast` 给投掷者打 `bw_owner`，`seg` 每次填充后：

```mcfunction
execute as @a[tag=bw_owner] at @s run playsound minecraft:entity.item.pickup master @s ~ ~ ~ 1 1.4 1
```

目标是玩家本人、坐标是他自己的 `~ ~ ~`、`minVolume = 1`，所以声音贴身、无方向感，人跑到哪响到哪。

---

## 四、文件

| 文件 | 作用 |
|---|---|
| `tick.mcfunction` | 自举 `s20`；前沿跑 `pace`（建桥触发不在 tick 里） |
| `advancement/consume_bridge.json` | `consume_item` 进度，消耗即调 `cast` |
| `cast.mcfunction` | 入口：清场 → 调 `cast_body` → 撤销进度 |
| `cast_body.mcfunction` | 方向采样、生成第 0 段并立即铺、打 `bw_owner`、串链 |
| `chain.mcfunction` | 递归生成 1..15 段 |
| `pace.mcfunction` / `step.mcfunction` | 2 tick 节拍 / 推进前沿 |
| `seg.mcfunction` / `build.mcfunction` | 填充当前段 / 三向 fill |
| `finish.mcfunction` / `sweep.mcfunction` | 收尾清理（段标记 + 投掷者标记） |
| `snd.mcfunction` / `tagowner.mcfunction` | 投掷者耳边播音 / 打 `bw_owner` 标记 |
| `rm_obj.mcfunction` | 宏：删记分项（缺失会让 `bootstrap` 空转） |
| `bootstrap.mcfunction` | 建记分项、重建统计口径、写 `cfg.s16` |
| `load.mcfunction` | 关调试、清未铺完的段 |
| `give.mcfunction` / `give_item.mcfunction` | 发物品 / 宏发指定数量 |
| `uninstall.mcfunction` | 全清 |
| `debug.mcfunction` / `dbg_on` / `dbg_off` | 诊断与调试开关 |

> 坑一：`execute as @a run function ...` 只换执行者，**不换坐标和朝向**，少了 `at @s` 函数里的 `~` / `^` 会落在世界原点。
>
> 坑二：`function` 调用失败在函数体内只报错、不中断，所以 `bootstrap` 会“看起来跑完了”（末尾 `cfg` 照样写入）但前面的记分项一条没改。改口径前先确认 `rm_obj` 存在。

---

## 五、记分项

| 记分项 | 类型 | 位置 | 含义 |
|---|---|---|---|
| `bw_idx` | dummy | 段 | 序号 0..15 |
| `bw_cid` | dummy | 段 | 桥流水号，收尾与音效定位用 |
| `bw_ax` | dummy | 段 | 0 沿 Z / 1 沿 X / 2 竖直 |
| `bw_cd` | dummy | 段 | 距下一段的剩余 tick（重置为 2） |
| `bw_k` | dummy | 假人 | `#now #dl #dx.. #adx.. #c #vert #axis #i #nxt #cid #neg #n #frontn` |

玩家 tag：`bw_owner`（最近一次投掷者）。
段 tag：`bw.seg` / `bw.front` / `bw.new` / `bw.tmp` / `bw.tmp2`。

---

## 六、边界与限制

- `replace #minecraft:replaceable` 只换空气、水、草、薄雪等，**不切实心方块**；朝下用必须下方本来有空间。
- 冷却 1.5 秒由原版 `use_cooldown` 管，改时长要同时改 `give`、`give_item` 和配方里的 `seconds`（三处）。
- 桥铺到未加载区块时 `fill` 静默失败，会断在区块边界。
- 进度 `bw_egg:consume_bridge` 只要“未完成”才会触发，任何手动测试后都要 `advancement revoke` 重置（`debug` 里已自动做）。
- 调试打印靠 `if data storage bw_egg:dbg {on:1b}`，注意不能写成 `if data ... on`（那只是判断 `on` 这个键存不存在，`0b` 也算存在）。

---

## 七、测试

```
/reload
/function bw_egg:debug     # 重置进度并确认主手识别为造桥蛋
/function bw_egg:give
```

右键一次：视线前 2 格开始长羊毛，每 2 tick 一段，拾取音效贴身响，热键栏出现 1.5 秒冷却条。不出东西就 `/function bw_egg:dbg_on` 看 `cast` 是否触发，或 `/execute as @p at @s run function bw_egg:cast` 绕过触发直接铺。