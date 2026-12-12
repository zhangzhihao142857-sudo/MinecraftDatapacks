# BedWarFireBall (26.3) —— 每 tick

# ① 右键检测：统计值 >0 说明这一 tick 前玩家点过右键
execute as @a[scores={fb_used=1..}] at @s run function fireball:on_use
scoreboard players set @a[scores={fb_used=1..}] fb_used 0

# ② 火球身上骑着 marker(=fb.trail)：还骑着 = 火球活着；掉在原地 = 火球已爆炸/消失
tag @e[type=minecraft:marker,tag=fb.trail] remove fb.live
execute as @e[type=minecraft:fireball] on passengers run tag @s add fb.live
execute as @e[type=minecraft:marker,tag=fb.trail] at @s unless entity @s[tag=fb.live] run function fireball:extinguish
