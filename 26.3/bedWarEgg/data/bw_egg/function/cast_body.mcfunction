# BedWarEgg (26.3) —— 建桥主体（as 玩家 / at 玩家），由 cast 同步调用
# ① 方向采样：A = 眼睛，B = 视线前方 2 格
execute at @s anchored eyes positioned ~ ~ ~ run summon minecraft:marker ~ ~ ~ {Tags:["bw.tmp"],NoGravity:1b}
execute at @s anchored eyes positioned ^ ^ ^2 run summon minecraft:marker ~ ~ ~ {Tags:["bw.tmp2"],NoGravity:1b}

execute store result score #dx bw_k run data get entity @e[type=minecraft:marker,tag=bw.tmp2,sort=nearest,limit=1] Pos[0] 1000
execute store result score #t bw_k run data get entity @e[type=minecraft:marker,tag=bw.tmp,sort=nearest,limit=1] Pos[0] 1000
scoreboard players operation #dx bw_k -= #t bw_k
execute store result score #dy bw_k run data get entity @e[type=minecraft:marker,tag=bw.tmp2,sort=nearest,limit=1] Pos[1] 1000
execute store result score #t bw_k run data get entity @e[type=minecraft:marker,tag=bw.tmp,sort=nearest,limit=1] Pos[1] 1000
scoreboard players operation #dy bw_k -= #t bw_k
execute store result score #dz bw_k run data get entity @e[type=minecraft:marker,tag=bw.tmp2,sort=nearest,limit=1] Pos[2] 1000
execute store result score #t bw_k run data get entity @e[type=minecraft:marker,tag=bw.tmp,sort=nearest,limit=1] Pos[2] 1000
scoreboard players operation #dz bw_k -= #t bw_k

scoreboard players operation #adx bw_k = #dx bw_k
execute if score #adx bw_k matches ..-1 run scoreboard players operation #adx bw_k *= #neg bw_k
scoreboard players operation #ady bw_k = #dy bw_k
execute if score #ady bw_k matches ..-1 run scoreboard players operation #ady bw_k *= #neg bw_k
scoreboard players operation #adz bw_k = #dz bw_k
execute if score #adz bw_k matches ..-1 run scoreboard players operation #adz bw_k *= #neg bw_k

scoreboard players set #vert bw_k 0
scoreboard players operation #c bw_k = #ady bw_k
scoreboard players operation #c bw_k -= #adx bw_k
execute if score #c bw_k matches 1.. run scoreboard players set #vert bw_k 1
scoreboard players operation #c bw_k = #ady bw_k
scoreboard players operation #c bw_k -= #adz bw_k
execute if score #c bw_k matches ..0 run scoreboard players set #vert bw_k 0

scoreboard players set #axis bw_k 0
scoreboard players operation #c bw_k = #adx bw_k
scoreboard players operation #c bw_k -= #adz bw_k
execute if score #c bw_k matches 0.. run scoreboard players set #axis bw_k 1
execute if score #vert bw_k matches 1 run scoreboard players set #axis bw_k 2

kill @e[type=minecraft:marker,tag=bw.tmp]
kill @e[type=minecraft:marker,tag=bw.tmp2]

# ② 桥流水号
scoreboard players add #cid bw_k 1
execute store result storage bw_egg:args c int 1 run scoreboard players get #cid bw_k
function bw_egg:tagowner

# ③ 第 0 段：落在视线前 2 格；竖直分支上抬 1 格，避免柱子从自己脚下起把自己顶出去
execute unless score #axis bw_k matches 2 at @s anchored eyes positioned ^ ^ ^2 run summon minecraft:marker ~ ~ ~ {Tags:["bw.seg","bw.new"],NoGravity:1b}
execute if score #axis bw_k matches 2 at @s anchored eyes positioned ^ ^ ^2 positioned ~ ~1 ~ run summon minecraft:marker ~ ~ ~ {Tags:["bw.seg","bw.new"],NoGravity:1b}
data modify entity @e[type=minecraft:marker,tag=bw.new,sort=nearest,limit=1] Rotation set from entity @s Rotation
scoreboard players operation @e[type=minecraft:marker,tag=bw.new,sort=nearest,limit=1] bw_cid = #cid bw_k
scoreboard players operation @e[type=minecraft:marker,tag=bw.new,sort=nearest,limit=1] bw_ax = #axis bw_k
scoreboard players set @e[type=minecraft:marker,tag=bw.new,sort=nearest,limit=1] bw_idx 0

# ④ 第 0 段立刻铺掉并成为前沿（必须在 bw.new 还在时做，否则找不到它）
execute as @e[type=minecraft:marker,tag=bw.new,sort=nearest,limit=1] at @s run function bw_egg:seg

# ⑤ 再串出 1..15 段
execute as @e[type=minecraft:marker,tag=bw.seg,tag=bw.new,sort=nearest,limit=1] at @s run function bw_egg:chain
tag @e[type=minecraft:marker,tag=bw.seg] remove bw.new

execute store result score #n bw_k if entity @e[type=minecraft:marker,tag=bw.seg]
execute store result score #frontn bw_k if entity @e[type=minecraft:marker,tag=bw.front]
execute if data storage bw_egg:dbg {on:1b} run tellraw @a {"text":"[BW] 生成段数=","extra":[{"score":{"name":"#n","objective":"bw_k"}},{"text":" / ax="},{"score":{"name":"#axis","objective":"bw_k"}},{"text":" / 前置="},{"score":{"name":"#frontn","objective":"bw_k"}}]}

