# 执行者 = 被命中实体，位置 = 采样点（不要写 at @s）
# by 两条互斥：有 tag 记击杀者；无 tag 退化为无归属伤害，避免整条 damage 解析失败
execute store result score #wb_hp wb.vec run data get entity @s Health 1
execute if score #wb_debug wb.vec matches 1.. if entity @a[tag=wb_shooter] run tellraw @a [{"text":"[WB] ","color":"dark_gray"},{"text":"攻击者 = ","color":"dark_aqua"},{"selector":"@a[tag=wb_shooter,limit=1]"},{"text":"  →  目标 = ","color":"dark_aqua"},{"selector":"@s"},{"text":"  HP = "},{"score":{"name":"#wb_hp","objective":"wb.vec"},"color":"yellow"}]
execute if score #wb_debug wb.vec matches 1.. unless entity @a[tag=wb_shooter] run tellraw @a [{"text":"[WB] ","color":"dark_gray"},{"text":"攻击者 = ","color":"red"},{"text":"<无 wb_shooter>","color":"red"},{"text":"  →  目标 = ","color":"dark_aqua"},{"selector":"@s"},{"text":"  HP = "},{"score":{"name":"#wb_hp","objective":"wb.vec"},"color":"yellow"}]
execute if entity @a[tag=wb_shooter] run damage @s 8 minecraft:sonic_boom by @a[tag=wb_shooter,limit=1]
execute unless entity @a[tag=wb_shooter] run damage @s 8 minecraft:sonic_boom
execute store result score #wb_hp wb.vec run data get entity @s Health 1
execute if score #wb_debug wb.vec matches 1.. if data entity @s Health run tellraw @a [{"text":"[WB]     剩余 HP = ","color":"gray"},{"score":{"name":"#wb_hp","objective":"wb.vec"},"color":"yellow"}]
execute if score #wb_debug wb.vec matches 1.. unless data entity @s Health run tellraw @a [{"text":"[WB]     目标已被击杀","color":"red"}]
