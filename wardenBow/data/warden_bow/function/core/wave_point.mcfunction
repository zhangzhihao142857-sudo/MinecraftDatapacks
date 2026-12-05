# 采样点：先结算伤害再铺柱体粒子；源坐标 = 采样点，不要写 at @s
# 排除非生物是必须的：物品实体自带 Health:5（经验球同），同一 tick 掉落的战利品会被余波打掉
execute positioned ~-0.6 ~-2.0 ~-0.6 as @e[type=!#warden_bow:not_living,tag=!wb_shooter,dx=1.2,dy=3.0,dz=1.2] if data entity @s Health run function warden_bow:core/strike
particle minecraft:sonic_boom ~ ~ ~ 0 0 0 0 1
execute positioned ^ ^ ^0.5 run particle minecraft:sonic_boom ~ ~ ~ 0 0 0 0 1
particle minecraft:sculk_soul ~ ~ ~ 0.08 0.08 0.08 0 1
scoreboard players operation #wb_mod wb.vec = #wb_len wb.vec
scoreboard players operation #wb_mod wb.vec %= #wb_three wb.vec
execute if score #wb_mod wb.vec matches 0 run particle minecraft:shriek{delay:0} ~ ~ ~ 0 0 0 0 1
execute if score #wb_mod wb.vec matches 0 run particle minecraft:sonic_boom ~ ~ ~ 0.15 0.15 0.15 0 2
