# 在当前位置生成粒子和标记实体
execute as @e[type=marker,tag=circle_main,limit=1] at @s run particle minecraft:end_rod ~ ~ ~
execute as @e[type=marker,tag=circle_main,limit=1] at @s run summon marker ~ ~ ~ {Tags:["circle_pixel"]}