# BedWarEgg (26.3) —— 推进一段（as 前沿 / at 前沿）
scoreboard players set @s bw_cd 2

# 第 15 段是最后一段：整桥铺完，清残留
execute if score @s bw_idx matches 15.. run function bw_egg:finish
execute if score @s bw_idx matches 15.. run return 0

scoreboard players operation #nxt bw_k = @s bw_idx
scoreboard players add #nxt bw_k 1
scoreboard players operation #mid bw_k = @s bw_cid

# 下一段 = 离自己 2 格、桥号相同、序号正好 +1 的最近 seg
tag @s remove bw.front
execute as @e[type=minecraft:marker,tag=bw.seg,distance=1.5..2.5,sort=nearest,limit=1] at @s if score @s bw_cid = #mid bw_k if score @s bw_idx = #nxt bw_k run function bw_egg:seg

# 上一段用完就删
kill @s