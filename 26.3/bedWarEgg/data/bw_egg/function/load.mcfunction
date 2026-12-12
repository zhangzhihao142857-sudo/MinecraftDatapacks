# BedWarEgg (26.3) —— 加载
execute unless data storage bw_egg:cfg s21 run function bw_egg:bootstrap
# reload 后调试默认关闭
data merge storage bw_egg:dbg {on:0b}
# 未铺完的段全清掉
tag @a remove bw_pending
kill @e[type=minecraft:marker,tag=bw.seg]
kill @e[type=minecraft:marker,tag=bw.front]