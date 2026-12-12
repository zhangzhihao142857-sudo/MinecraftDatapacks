# BedWarEgg (26.3) —— 入口：清场 -> 同步建桥（不延迟）
# 调用约定：as 玩家 / at 玩家（进度奖励函数）
execute if data storage bw_egg:dbg {on:1b} run say §b[BW] cast 触发

# 同一时刻只允许一条桥：抹掉上一轮没走完的路径标记，已铺的羊毛不动
kill @e[type=minecraft:marker,tag=bw.seg]
kill @e[type=minecraft:marker,tag=bw.front]
kill @e[type=minecraft:marker,tag=bw.tmp]
kill @e[type=minecraft:marker,tag=bw.tmp2]
tag @a remove bw_owner
tag @a remove bw_pending

function bw_egg:cast_body

# 撤销进度，下一次消耗才能再次触发
advancement revoke @s only bw_egg:consume_bridge