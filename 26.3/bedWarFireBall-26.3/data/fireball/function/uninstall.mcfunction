# BedWarFireBall (26.3) —— 卸载前清理
# 还原 load 里改掉的游戏规则（若你的世界原本就是 false，跑完请手动改回 false）
gamerule mob_griefing true

forceload remove 0 0
execute in minecraft:the_nether run forceload remove 0 0
execute in minecraft:the_end run forceload remove 0 0
kill @e[type=minecraft:marker,tag=fb.trail]
kill @e[type=minecraft:marker,tag=fb.dir]
tag @e[type=minecraft:fireball,tag=fb.ball] remove fb.ball
scoreboard objectives remove fb_used
data remove storage fireball:dir vector
data remove storage fireball:dir kb
data remove storage fireball:dir init