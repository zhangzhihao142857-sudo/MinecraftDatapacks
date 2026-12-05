# Pi >= 0 的情况: Pi += 2*(x-y) + 1, x++, y--
# x++ 对应 Minecraft 的 x 方向 +1
# y-- 对应 Minecraft 的 z 方向 -1
execute as @e[type=marker,tag=circle_main,limit=1] at @s run tp @s ~1 ~ ~-1

scoreboard players operation @e[type=marker,tag=circle_main,limit=1] circle_p += @e[type=marker,tag=circle_main,limit=1] circle_x
scoreboard players operation @e[type=marker,tag=circle_main,limit=1] circle_p -= @e[type=marker,tag=circle_main,limit=1] circle_y
scoreboard players operation @e[type=marker,tag=circle_main,limit=1] circle_p += @e[type=marker,tag=circle_main,limit=1] circle_x
scoreboard players operation @e[type=marker,tag=circle_main,limit=1] circle_p -= @e[type=marker,tag=circle_main,limit=1] circle_y
scoreboard players add @e[type=marker,tag=circle_main,limit=1] circle_p 1
scoreboard players add @e[type=marker,tag=circle_main,limit=1] circle_x 1
scoreboard players remove @e[type=marker,tag=circle_main,limit=1] circle_y 1

# 在当前位置放置 circle_pixel 标记实体
execute as @e[type=marker,tag=circle_main,limit=1] at @s run summon marker ~ ~ ~ {Tags:["circle_pixel"]}

function circle:draw_circle