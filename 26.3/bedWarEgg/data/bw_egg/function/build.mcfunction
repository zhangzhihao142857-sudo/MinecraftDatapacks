# BedWarEgg (26.3) —— 3 格宽 × 2 格长 × 1 格高（as 段，坐标已对齐方块）
# 只替换可替换方块：撞到实心处自然留空，不切地形
# bw_ax 1：沿 X 飞 -> 长 2 在 X，宽 3 在 Z
execute if score @s bw_ax matches 1 run fill ~ ~ ~-1 ~1 ~ ~1 minecraft:white_wool replace #minecraft:replaceable
# bw_ax 0：沿 Z 飞 -> 长 2 在 Z，宽 3 在 X
execute if score @s bw_ax matches 0 run fill ~-1 ~ ~ ~1 ~ ~1 minecraft:white_wool replace #minecraft:replaceable
# bw_ax 2：近乎竖直 -> 横截面 3×3、纵向 2 格，否则只有 1 格厚立不住
execute if score @s bw_ax matches 2 run fill ~-1 ~ ~-1 ~1 ~1 ~1 minecraft:white_wool replace #minecraft:replaceable