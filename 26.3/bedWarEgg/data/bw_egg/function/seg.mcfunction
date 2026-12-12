# BedWarEgg (26.3) —— 填充当前段并把它设为前沿（as 段 / at 段）
execute at @s align xyz positioned ~ ~-1 ~ run function bw_egg:build
function bw_egg:snd
tag @s add bw.front
scoreboard players set @s bw_cd 2