execute if entity @s[tag=hunter] run title @s actionbar {"text":"You cannot change identity","color":"red","bold":true}

execute if entity @s[tag=hunter] run return fail

execute if entity @s[tag=runner] run title @s actionbar {"text":"You cannot change identity","color":"red","bold":true}

execute if entity @s[tag=runner] run return fail

tag @s add hunter
tag @s remove runner
# 已选过身份：之后重载/重进都不再弹选择菜单
tag @s add ht_joined
title @s actionbar {"text":"You are now hunter","color":"#c1e10f","bold":true}
playsound entity.player.levelup player @s ~ ~ ~ 5 1
# 成为猎人即刻发指南针；死亡计数对齐，避免下一轮 tick 再补一次
function ht:kit/hunter
scoreboard players operation @s ht.seen = @s ht.death
scoreboard players set @s ht.kit 0
# 没开局就自动开局，否则 #on=0 时 tick 直接 return fail，指南针永远不被写入
execute if score #on ht.c matches 0 run function ht:start