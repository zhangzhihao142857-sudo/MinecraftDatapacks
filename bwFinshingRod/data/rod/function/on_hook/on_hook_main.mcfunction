#如果没有有伤害的鱼漂直接结束（减小开销/退出循环）
execute unless entity @e[type=fishing_bobber,tag=hit] run return 0
#为一个满足要求（被钩住的玩家）添加标记（如果多个玩家互相pvp同时触发条件将会在接下来的游戏刻依次执行，防止人员判定bug）
execute as @e[type=fishing_bobber,tag=hit] at @s run execute positioned ~ ~-1.44 ~ run execute unless entity @a[tag=victim] unless score @p[distance=..1.0] id = @s id run tag @p[distance=..1.0,limit=1] add victim
#受伤者执行函数
execute as @a[tag=victim,limit=1] at @s run execute if entity @p[scores={rod=1..},tag=has_bw_rod,tag=!victim] run function rod:on_hook/damage

#执行完伤害，删除鱼漂，实现脱钩，避免重复伤害（碰撞箱遍历检测）
execute as @e[type=fishing_bobber,tag=hit] at @s run execute positioned ~ ~-1.44 ~ run execute if entity @a[distance=..1.0,tag=victim] run kill @s
execute as @e[type=fishing_bobber,tag=hit] at @s run execute positioned ~ ~-0.94 ~ run execute if entity @a[distance=..1.0,tag=victim] run kill @s
execute as @e[type=fishing_bobber,tag=hit] at @s run execute positioned ~ ~-0.44 ~ run execute if entity @a[distance=..1.0,tag=victim] run kill @s
#清除玩家标记，准备处理余下玩家
tag @a[tag=victim] remove victim
#落地上删除
execute as @e[type=fishing_bobber,tag=hit,nbt={OnGround:1b}] run kill @s
#落水里删除
execute as @e[type=fishing_bobber,tag=hit] if predicate rod:in_water run kill @s
#开启循环检测：如果距离较远，一个游戏刻鱼漂没有勾到实体则继续检测，直到达成触发条件
schedule function rod:on_hook 1t append