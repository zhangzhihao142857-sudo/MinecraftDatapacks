# 初始化圆绘制系统 - Bresenham算法（八分之一圆）
# 先清除旧的实体和计分板
function circle:delete
# 创建圆心标记实体
summon marker ~ ~ ~ {Tags:["circle_center"]}

# 创建画圆标记实体（初始在圆心）
summon marker ~ ~ ~ {Tags:["circle_main"]}

# 设置半径 r
scoreboard players set @e[type=marker,tag=circle_center,limit=1] circle_r 10

# 先设置计数器
scoreboard players set @e[type=marker,tag=circle_main,limit=1] circle_count 10

# 循环tp r次找到起始位置
function circle:move_to_start