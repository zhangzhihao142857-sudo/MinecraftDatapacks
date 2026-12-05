# 初始化：射程 / 粒子间隔 / 弓耐久 / 调试等级
scoreboard objectives add wb.vec dummy
scoreboard players set #wb_range wb.vec 24
scoreboard players set #wb_three wb.vec 3
scoreboard players set #wb_max wb.vec 384
scoreboard players set #wb_k wb.vec 1000
scoreboard players set #wb_debug wb.vec 0
scoreboard players set #wb_hp wb.vec 0
kill @e[type=minecraft:marker,tag=wb_dir]
