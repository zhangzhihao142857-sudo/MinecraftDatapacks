



# 结束/重置整局：停循环 -> 摘身份与选择标记 -> 清临时标签 -> 收指南针 -> 清分数与宏参数
scoreboard players set #on ht.c 0
tag @a remove hunter
tag @a remove runner
tag @a remove ht_joined
tag @e[tag=ht_target] remove ht_target
clear @a minecraft:compass[minecraft:custom_data={ht_compass:true}]
scoreboard players reset * ht.death
scoreboard players reset * ht.seen
scoreboard players reset * ht.kit
scoreboard players reset * ht.seenleave
# data remove 的 path 必填，整棵 storage 删不掉，只能逐键删
data remove storage ht:args x
data remove storage ht:args y
data remove storage ht:args z
data remove storage ht:args dim
data remove storage ht:args slot