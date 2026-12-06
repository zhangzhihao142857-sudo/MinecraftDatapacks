# 执行者 = 玩家；方向 = 玩家视线（与箭发射瞬间的 yaw/pitch 相同）
# 断言：非玩家直接中止，避免 tag 打错实体
execute unless entity @s[type=minecraft:player] run return fail
playsound minecraft:entity.warden.sonic_boom hostile @a ~ ~ ~ 5 1
tag @a remove wb_shooter
tag @s add wb_shooter
scoreboard players set #wb_len wb.vec 0
execute if score #wb_debug wb.vec matches 2 run tellraw @a [{"text":"[WB] ③ 发射：从眼睛出发，射程 "},{"score":{"name":"#wb_range","objective":"wb.vec"},"color":"yellow"},{"text":" 格"}]
execute at @s anchored eyes positioned ^ ^ ^0 anchored feet run function warden_bow:core/wave
tag @s remove wb_shooter
