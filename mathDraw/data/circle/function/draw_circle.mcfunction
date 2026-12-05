# 渲染所有标记点
function circle:render

# 检查循环条件 x <= y，满足则继续迭代
execute if score @e[type=marker,tag=circle_main,limit=1] circle_x < @e[type=marker,tag=circle_main,limit=1] circle_y run schedule function circle:iterate 10t replace

