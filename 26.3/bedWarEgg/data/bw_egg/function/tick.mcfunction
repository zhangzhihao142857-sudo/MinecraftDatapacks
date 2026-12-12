# BedWarEgg (26.3) —— 每 tick
# 建桥由进度触发器 bw_egg:consume_bridge 直接调 cast，这里只推进前沿
execute unless data storage bw_egg:cfg s21 run function bw_egg:bootstrap
execute as @e[type=minecraft:marker,tag=bw.front] at @s run function bw_egg:pace