# BedWarFireBall (26.3) —— 发射
# 执行环境：as 玩家 / at 玩家（需要玩家的位置和朝向）

# ① 让游戏自己算方向：世界原点、保持玩家朝向 summon 一个 marker 往前推 1 格，
#    它的 Pos 就是视线单位向量（想改速度就改这里的 ^ ^ ^1）
execute positioned 0.0 0.0 0.0 run summon minecraft:marker ^ ^ ^1 {Tags:["fb.dir"]}
data modify storage fireball:dir vector set from entity @e[type=minecraft:marker,tag=fb.dir,limit=1] Pos
kill @e[type=minecraft:marker,tag=fb.dir]

# ② 在眼前 1 格召唤恶魂火球
#    ExplosionPower:1b = 原版恶魂火球威力（伤人、有击退；破方块/点火已由 load 的 mobGriefing false 关掉）
#    power 是“每刻加速度”不是初速度，所以一律填 0，速度交给 ③ 的 Motion
execute anchored eyes positioned ^ ^ ^1 run summon minecraft:fireball ~ ~ ~ {Tags:["fb.new","fb.ball"],ExplosionPower:2b,power:[0.0d,0.0d,0.0d],Motion:[0.0d,0.0d,0.0d],Passengers:[{id:"minecraft:marker",Tags:["fb.trail"]}]}

# ③ 赋初速度：Motion = 视线向量
data modify entity @e[type=minecraft:fireball,tag=fb.new,limit=1] Motion set from storage fireball:dir vector
tag @e[type=minecraft:fireball,tag=fb.new] remove fb.new
