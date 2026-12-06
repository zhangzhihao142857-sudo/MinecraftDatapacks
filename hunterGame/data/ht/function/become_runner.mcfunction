tag @s add runner
tag @s remove hunter
# 已选过身份：之后重载/重进都不再弹选择菜单
tag @s add ht_joined
# 猎物不持有追踪指南针
clear @s minecraft:compass[minecraft:custom_data={ht_compass:true}]
title @s actionbar {"text":"You are now runner","color":"#e19b0f","bold":true}
playsound entity.player.levelup player @s ~ ~ ~ 5 1