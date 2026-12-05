# Pi < 0 的情况: Pi += 2*x + 1, x++
# 更新 Pi 值
scoreboard players operation @e[type=marker,tag=circle_main,limit=1] circle_p += @e[type=marker,tag=circle_main,limit=1] circle_x
scoreboard players operation @e[type=marker,tag=circle_main,limit=1] circle_p += @e[type=marker,tag=circle_main,limit=1] circle_x
scoreboard players add @e[type=marker,tag=circle_main,limit=1] circle_p 1

# x++
scoreboard players add @e[type=marker,tag=circle_main,limit=1] circle_x 1

# 标记实体向 x 方向移动 +1
execute as @e[type=marker,tag=circle_main,limit=1] at @s run tp @s ~1 ~ ~

# 在当前位置放置 circle_pixel 标记实体
execute as @e[type=marker,tag=circle_main,limit=1] at @s run summon marker ~ ~ ~ {Tags:["circle_pixel"]}

# 继续绘制
function circle:draw_circle