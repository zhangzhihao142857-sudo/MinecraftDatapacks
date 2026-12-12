# 回响之箭：记向量 -> 删箭 -> 发射
execute as @e[type=#minecraft:arrows,tag=wb_echo,limit=1] store result score #wb_vx wb.vec run data get entity @s Motion[0] 1000
execute as @e[type=#minecraft:arrows,tag=wb_echo,limit=1] store result score #wb_vy wb.vec run data get entity @s Motion[1] 1000
execute as @e[type=#minecraft:arrows,tag=wb_echo,limit=1] store result score #wb_vz wb.vec run data get entity @s Motion[2] 1000
kill @e[type=#minecraft:arrows,tag=wb_echo]
function warden_bow:core/launch
