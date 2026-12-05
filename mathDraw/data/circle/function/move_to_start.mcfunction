# 将标记实体从圆心 tp 到起始位置 (0, r)
# 每次向 z 正方向移动 1 格（对应算法的 y 轴）
execute as @e[type=marker,tag=circle_main,limit=1] at @s run tp @s ~ ~ ~1

# 计数器减 1
scoreboard players remove @e[type=marker,tag=circle_main,limit=1] circle_count 1

# 如果计数器 > 0，继续循环
execute if score @e[type=marker,tag=circle_main,limit=1] circle_count matches 0.. run function circle:move_to_start

# 循环结束后，初始化算法变量
execute as @e[type=marker,tag=circle_main,limit=1] at @s run summon marker ~ ~ ~ {Tags:["circle_pixel"]}

# x = 0
scoreboard players set @e[type=marker,tag=circle_main,limit=1] circle_x 0
# y = r
scoreboard players operation @e[type=marker,tag=circle_main,limit=1] circle_y = @e[type=marker,tag=circle_center,limit=1] circle_r
# P0 = 1 - r (初始决策参数)
scoreboard players set @e[type=marker,tag=circle_main,limit=1] circle_p 1
scoreboard players operation @e[type=marker,tag=circle_main,limit=1] circle_p -= @e[type=marker,tag=circle_center,limit=1] circle_r

# 开始绘制
function circle:draw_circle