# BedWarEgg (26.3) —— 前沿节拍（as 前沿 / at 前沿）：每 2 tick 推进一段
scoreboard players remove @s bw_cd 1
execute if score @s bw_cd matches ..0 run function bw_egg:step