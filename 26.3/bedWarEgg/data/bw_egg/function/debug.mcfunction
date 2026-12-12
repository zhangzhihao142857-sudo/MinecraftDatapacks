# BedWarEgg (26.3) —— 诊断（玩家执行 /function bw_egg:debug）
say §e==== BedWarEgg 诊断 ====
say §7[0] 触发器：进度 bw_egg:consume_bridge（未完成才能再次触发）
advancement revoke @s only bw_egg:consume_bridge
say §7    已重置该进度，下一次使用即会触发

say §7[1] 主手 / 副手是否为造桥蛋：
execute if items entity @s weapon.mainhand minecraft:echo_shard[minecraft:custom_data~{bw_egg:true}] run say §a 主手是
execute unless items entity @s weapon.mainhand minecraft:echo_shard[minecraft:custom_data~{bw_egg:true}] run say §c 主手不是
execute if items entity @s weapon.offhand minecraft:echo_shard[minecraft:custom_data~{bw_egg:true}] run say §a 副手是

say §7[2] 段标记存活数：
execute store result score #n bw_k if entity @e[type=minecraft:marker,tag=bw.seg]
scoreboard players get #n bw_k
execute store result score #n bw_k if entity @e[type=minecraft:marker,tag=bw.front]
scoreboard players get #n bw_k

say §7[3] 前沿状态（idx / ax / cd）：
execute as @e[type=minecraft:marker,tag=bw.front,limit=1,sort=nearest] run scoreboard players get @s bw_idx
execute as @e[type=minecraft:marker,tag=bw.front,limit=1,sort=nearest] run scoreboard players get @s bw_ax
execute as @e[type=minecraft:marker,tag=bw.front,limit=1,sort=nearest] run scoreboard players get @s bw_cd

say §7[4] 手动测试：/execute as @p at @s run function bw_egg:cast