# BedWarFireBall —— 每 tick
# 火球身上骑着 marker(=fb.trail)：marker 还骑着说明火球活着，掉在原地说明火球已经爆炸/消失了
tag @e[type=minecraft:marker,tag=fb.trail] remove fb.live
execute as @e[type=minecraft:fireball] on passengers run tag @s add fb.live
execute as @e[type=minecraft:marker,tag=fb.trail] at @s unless entity @s[tag=fb.live] run function fireball:extinguish