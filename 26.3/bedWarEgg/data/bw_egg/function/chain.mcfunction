# BedWarEgg (26.3) —— 造链（as 父段 / at 父段）
# 关键：先把父段自己的 bw.new 摘掉，否则 @e[tag=bw.new,sort=nearest] 会选中父段自己，序号全写错
tag @s remove bw.new

scoreboard players operation #i bw_k = @s bw_idx
execute if score #i bw_k matches 15.. run return 0

execute at @s positioned ^ ^ ^2 run summon minecraft:marker ~ ~ ~ {Tags:["bw.seg","bw.new"],NoGravity:1b}
data modify entity @e[type=minecraft:marker,tag=bw.new,sort=nearest,limit=1] Rotation set from entity @s Rotation
scoreboard players operation @e[type=minecraft:marker,tag=bw.new,sort=nearest,limit=1] bw_cid = @s bw_cid
scoreboard players operation @e[type=minecraft:marker,tag=bw.new,sort=nearest,limit=1] bw_ax = @s bw_ax
scoreboard players operation @e[type=minecraft:marker,tag=bw.new,sort=nearest,limit=1] bw_idx = #i bw_k
scoreboard players add @e[type=minecraft:marker,tag=bw.new,sort=nearest,limit=1] bw_idx 1

execute as @e[type=minecraft:marker,tag=bw.new,sort=nearest,limit=1] at @s run function bw_egg:chain