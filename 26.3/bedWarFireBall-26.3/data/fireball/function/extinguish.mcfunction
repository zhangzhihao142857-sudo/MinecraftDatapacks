# BedWarFireBall (26.3) —— 爆点灭火
# 执行者 = 掉在爆点的追踪 marker，位置就是爆点
# 只把 fire 换成空气，其它方块一动不动（fill 的 replace 只命中 fire）
fill ~-6 ~-6 ~-6 ~6 ~6 ~6 minecraft:air replace minecraft:fire
kill @s
