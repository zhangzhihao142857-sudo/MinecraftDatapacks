# 判断Pi的值并更新
execute if score @e[type=marker,tag=circle_main,limit=1] circle_p matches ..-1 run function circle:case_negative
execute if score @e[type=marker,tag=circle_main,limit=1] circle_p matches 0.. run function circle:case_positive