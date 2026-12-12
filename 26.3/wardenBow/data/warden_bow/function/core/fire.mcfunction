# 找刚射出的箭并分流：判空必须放在最前，否则后两支会误判
tag @e[type=#minecraft:arrows] remove wb_arrow
tag @e[type=#minecraft:arrows] remove wb_echo
execute as @e[type=#minecraft:arrows,distance=..4,sort=nearest,limit=1] run tag @s add wb_arrow
execute as @e[type=#minecraft:arrows,tag=wb_arrow,limit=1] if data entity @s item.components."minecraft:custom_data".warden_arrow run tag @s add wb_echo
execute if score #wb_debug wb.vec matches 2 unless entity @e[type=#minecraft:arrows,tag=wb_arrow] run tellraw @a {"text":"[WB] ② 分支：4 格内没找到刚射出的箭 → 退回相机角度","color":"yellow"}
execute if score #wb_debug wb.vec matches 2 if entity @e[type=#minecraft:arrows,tag=wb_arrow] unless entity @e[type=#minecraft:arrows,tag=wb_echo] run tellraw @a {"text":"[WB] ② 分支：抓到箭，但不是回响之箭 → 不触发","color":"yellow"}
execute if score #wb_debug wb.vec matches 2 if entity @e[type=#minecraft:arrows,tag=wb_echo] run tellraw @a {"text":"[WB] ② 分支：回响之箭 → 删箭并发声波","color":"green"}
execute unless entity @e[type=#minecraft:arrows,tag=wb_arrow] run function warden_bow:core/fire_camera
execute if entity @e[type=#minecraft:arrows,tag=wb_arrow] unless entity @e[type=#minecraft:arrows,tag=wb_echo] run function warden_bow:core/wrong_arrow
execute if entity @e[type=#minecraft:arrows,tag=wb_echo] run function warden_bow:core/fire_arrow
