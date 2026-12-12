# BedWarFireBall —— 卸载前清理
forceload remove 0 0
execute in minecraft:the_nether run forceload remove 0 0
execute in minecraft:the_end run forceload remove 0 0
kill @e[type=minecraft:marker,tag=fb.trail]
kill @e[type=minecraft:marker,tag=fb.dir]
tag @e[type=minecraft:fireball,tag=fb.ball] remove fb.ball
data remove storage fireball:dir vector