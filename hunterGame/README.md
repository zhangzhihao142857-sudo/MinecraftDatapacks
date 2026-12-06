# Hunter Game · 指南针追踪 + 猎人重生

Minecraft Java **1.21.1**，`pack_format 48`，命名空间 `ht`。
两块核心：**猎人的指南针永远指向最近的猎物**、**猎人死亡重生后自动补发指南针**。

## 一、开始用

```mcfunction
/reload
/function ht:become_runner      # 谁当猎物（可以多人，指南针指向最近的那个）
/function ht:become_hunter      # 谁当猎人（每人发一枚 Hunter Compass，没开局会自动开局）
/function ht:start              # 手动开局
/function ht:stop               # 暂停（指南针停在最后一次的位置）
/function ht:end_game           # 结束整局：停循环 + 摘身份 + 收指南针 + 清分数
```

`/reload` 时会先跑一遍 `ht:end_game` 把状态清干净，再把 `#on` 置 1 并挂上循环——所以重载完就是**运行中**，只是场上还没有身份。

重载后、以及每个没选过身份的玩家进入世界时，聊天栏会自动出现一行可点击的「加入猎人 / 加入猎物」，点一下就直接入队，不用敲命令。选过之后会挂上 `ht_joined` 标记，重载或重进都不再打扰。

## 二、指南针怎么做到指向实体

要点：**原版指南针的针完全由物品里的 `minecraft:lodestone_tracker` 组件决定**，组件里写的是一个固定坐标，不是实体。所以做法是每 2 刻把这个坐标改成猎物当前所在的方块坐标，指针就「跟」过去了。

组件格式（1.21.1）：

```
minecraft:lodestone_tracker={target:{dimension:"minecraft:overworld",pos:[I;0,64,0]},tracked:false}
```

- `pos` 是 **int 数组** `[I;x,y,z]`，不能是 `Pos` 那种 double 列表，所以坐标要先取整
- `dimension` 必须和玩家所在维度一致，否则针会乱转
- **`tracked` 必须写 `false`**：写 `true` 表示「去校验这个坐标上是不是真有磁石方块」，而目标位置是空气，物品每刻校验失败就会把绑定作废、指针随机旋转——这就是早先「指南针抖/乱转」的根因

### 三步流程（`ht:compass/track`，执行者 = 猎人）

1. **找目标**：`execute as @e[tag=runner,sort=nearest,limit=1] run tag @s add ht_target`
2. **取数据**：
   - 坐标：`execute store result storage ht:args x int 1 run data get entity … Pos[0] 1`（`1` 是缩放，顺手把 double 取整）
   - 维度：`data modify storage ht:args dim set from entity … Dimension`（**字符串不能 store，只能 `data modify set from`**）
3. **写回**：宏函数 `ht:compass/write` 用 `$(x) $(y) $(z) $(dim) $(slot)` 拼出组件，`item replace` 覆盖那一个槽位。

### 为什么必须用宏

`item replace` 里的组件是**命令文本**，坐标是运行时才知道的数，没法直接塞进去。宏就是「把参数拼进命令再执行」：

```mcfunction
# ht:compass/write.mcfunction（整份文件只有一行，行首 $ 表示这一行要替换）
$item replace entity @s $(slot) with minecraft:compass[…pos:[I;$(x),$(y),$(z)]…,dimension:"$(dim)"…]
```

调用方式（参数来自 storage，所以参数是动态的）：

```mcfunction
function ht:compass/write with storage ht:args
```

### 槽位定位

分两步，保证「玩家手上那枚」一定被更新：

1. `ht:compass/hand`（宏）用 `@s SelectedItemSlot` 取手持槽位号 `$(n)`，直接命中主手那一格
2. 手持不是指南针时，再扫背包 0–35 与副手；每一行都带 `unless data storage ht:args slot` 守卫，**首个命中即锁定**，不会被后面的槽位覆盖

```mcfunction
execute unless data storage ht:args slot if data entity @s Inventory[{Slot:0b}].components."minecraft:custom_data".ht_compass run data modify storage ht:args slot set value "container.0"
…
execute unless data storage ht:args slot if data entity @s Inventory[{Slot:-106b}].components."minecraft:custom_data".ht_compass run data modify storage ht:args slot set value "weapon.offhand"
execute if data storage ht:args slot run function ht:compass/write with storage ht:args
```

副手在 NBT 里是 `{Slot:-106b}`，在 `item replace` 里是 `weapon.offhand`。

## 三、猎人死亡重生

用 `deathCount` 判据，不用 tick 轮询玩家血量：

```mcfunction
scoreboard objectives add ht.death deathCount
```

**死者在死亡界面里是被移出世界的，`@a` 选不到他**——这一条正好可以利用：

| 阶段 | 现象 | 处理 |
| --- | --- | --- |
| 死亡 | `ht.death` +1，人从世界移除 | 选不到，`check` 跑不到他 |
| 重生 | 人回到世界 | `check` 发现 `ht.death > ht.seen` → `ht.kit = 1` |
| 补装 | 同一轮 `tick` 里立刻执行 `apply` | `clear @s` + 发指南针 + 清零标记 |

所以不需要任何计时器，也不会出现「给死人发东西」。重生地就是玩家自己的重生点（床/世界出生点），想统一出生点就自己 `/spawnpoint`。

`ht:respawn/apply` 里的 `clear @s` 是有意的：猎人的死亡惩罚是**除了指南针什么都不留**。想让猎人多带点东西，改 `ht:kit/hunter`。

## 四、文件清单

```
hunterGame/
├── pack.mcmeta
└── data/
    ├── minecraft/tags/function/
    │   ├── load.json                 → ht:load
    │   └── tick.json                 （留空，本包用 schedule 不用 tick）
    └── ht/function/
        ├── load.mcfunction           计分板 + end_game 清场 + 置运行 + 挂 2t 循环
        ├── tick.mcfunction           每 2 刻：身份菜单 → 死亡检测 → 重生补装 → 刷新指南针
        ├── start.mcfunction          开始
        ├── stop.mcfunction           暂停
        ├── end_game.mcfunction       结束整局：停循环 + 摘身份 + 收指南针 + 清分数/宏参数
        ├── menu.mcfunction           可点击的身份选择菜单（发给还没有 ht_joined 的玩家）
        ├── become_hunter.mcfunction  加入猎人阵营 + 发指南针 + 记死亡基线
        ├── become_runner.mcfunction  加入猎物阵营 + 收回指南针
        ├── kit/hunter.mcfunction     猎人装备（默认只有指南针）
        ├── respawn/check.mcfunction  比对 deathCount，置补装标记
        ├── respawn/apply.mcfunction  重生后补装
        ├── compass/hand.mcfunction   宏：用 SelectedItemSlot 锁定手持槽位
        ├── compass/track.mcfunction  找最近猎物 → 取坐标 → 锁槽位 → 调宏
        └── compass/write.mcfunction  宏：把坐标写进指南针组件
```

## 五、可调项

| 想改什么 | 改哪里 |
| --- | --- |
| 刷新频率（默认 2 刻 = 0.1 秒） | `load.mcfunction` 与 `tick.mcfunction` 里的 `2t`，两处一起改 |
| 猎人重生带什么 | `kit/hunter.mcfunction` |
| 指南针名字 / 描述 / 颜色 | `kit/hunter.mcfunction` 与 `compass/write.mcfunction`（两处要一致，否则刷新后名字会变） |
| 追踪谁 | `compass/track.mcfunction` 里的 `tag=runner` |
| 重载后是否自动开局 | `load.mcfunction` 里的 `scoreboard players set #on ht.c 1` |

## 六、已知限制

- **只有一个最近的猎物会被追踪**，多人猎物时指针只指最近那位；
- **跨维度**时组件里的 `dimension` 是猎物的维度，指南针在别的维度里会按原版规则乱转（这是 `lodestone_tracker` 本身的行为，不是 bug）。
- 每次刷新都会 `item replace` 重写指南针，所以**玩家对指南针做的改名、附魔会被冲掉**（组件是固定模板）。
- 玩家把指南针丢在地上、放进箱子或拿在光标上时不刷新，拿回背包后 0.1 秒内自动恢复。
- 原版指针是瞬时赋值、没有插值，2 刻刷新在跑动中仍有约 0.1 秒滞后，看起来是「跳」而不是「平滑转」。
- 猎物位置只通过指南针暴露。

## 七、身份选择菜单

`ht:menu` 发的两条 `tellraw` 里，两个身份按钮用文本组件的 `clickEvent` 实现（1.21.1 的字段是 `clickEvent.value` 与 `hoverEvent.contents`，1.21.5 之后才改名）：

```json
{"text":"[ 加入猎人 ]","color":"#c1e10f","bold":true,
 "clickEvent":{"action":"run_command","value":"/function ht:become_hunter"},
 "hoverEvent":{"action":"show_text","contents":{"text":"点击成为猎人，并获得 Hunter Compass","color":"gray"}}}
```

弹出时机只有两个：

| 时机 | 由谁触发 | 判据 |
| --- | --- | --- |
| `/reload` | `load.mcfunction` 末尾 `execute as @a[tag=!ht_joined] run function ht:menu` | `end_game` 已清掉 `ht_joined` |
| 新进入世界 | `tick.mcfunction` 第一行 | `tag=!ht_joined` 且 `ht.leave ≠ ht.seenleave` |

加入检测用的是 `leave_game` 统计：玩家退出时该统计 +1（发生在离线状态），而 `ht.seenleave` 停留在上一次会话的值，所以重新进入那一刻两者必然不等；`ht:menu` 发完立刻把 `ht.seenleave` 同步成 `ht.leave`，同一次会话里就不会重复弹。

选过之后 `become_hunter` / `become_runner` 会给玩家挂 `ht_joined`，从此重载、重进都不再弹。想给所有人重发菜单，跑一次 `/function ht:end_game` 再 `/function ht:menu`。

**注意**：`clickEvent` 的 `run_command` 是以玩家自己的权限执行的，`/function` 需要权限等级 2——单人开作弊、或服务器里给玩家 op 才点得动。