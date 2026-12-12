# BedWarFireBall —— 发射
# 执行者必须是“玩家”（as 玩家 / at 玩家），由 use_fireball 进度奖励触发，也可以手动 /execute as @p at @p run function fireball:shoot 调用

# 重置进度，下一次右键还能触发
advancement revoke @s only fireball:use_fireball

# ① 让游戏自己算方向：在世界原点、保持玩家朝向召唤 marker，把它往前推 1 格；
#    推到的地方 Pos 就是“视线方向 × 1 格”的向量（长度 1 = 初速度 1 格/tick）
#    想改速度就改这里的 ^ ^ ^1：^ ^ ^2 = 每 tick 2 格（更快）
execute positioned 0.0 0.0 0.0 run summon minecraft:marker ^ ^ ^1 {Tags:["fb.dir"]}
data modify storage fireball:dir vector set from entity @e[type=minecraft:marker,tag=fb.dir,limit=1] Pos
kill @e[type=minecraft:marker,tag=fb.dir]

# ② 在眼前 1 格召唤火球
#    ⚠ 1.21.1 里火球的 power 是“每刻加速度”，不是初速度：只写 power 火球会从零速起步、几乎原地不动。
#    所以 power 一律填 0，速度全部交给 ③ 的 Motion。
execute anchored eyes positioned ^ ^ ^1 run summon minecraft:fireball ~ ~ ~ {Tags:["fb.new","fb.ball"],ExplosionPower:1b,power:[0.0d,0.0d,0.0d],Motion:[0.0d,0.0d,0.0d],Passengers:[{id:"minecraft:marker",Tags:["fb.trail"]}]}

# ③ 赋初速度：Motion = 视线向量（这是真正让火球“自动飞出去”的一行）
data modify entity @e[type=minecraft:fireball,tag=fb.new,limit=1] Motion set from storage fireball:dir vector
tag @e[type=minecraft:fireball,tag=fb.new] remove fb.new