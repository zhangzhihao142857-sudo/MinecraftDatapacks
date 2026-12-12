# BedWarFireBall —— 爆点灭火
# 执行者 = 掉在爆点的追踪 marker（at 该 marker）
# 用 fill 把火球能点到的范围内的 fire 全部替换成空气，其它方块一动不动
fill ~-4 ~-4 ~-4 ~4 ~4 ~4 minecraft:air replace minecraft:fire
kill @s