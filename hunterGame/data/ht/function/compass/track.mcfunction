# 以猎人为执行者：找最近猎物 -> 坐标/维度写 storage -> 锁定槽位 -> 宏写回物品
tag @e[tag=ht_target] remove ht_target
execute as @e[tag=runner,sort=nearest,limit=1] run tag @s add ht_target
execute unless entity @e[tag=ht_target,limit=1] run return fail
data remove storage ht:args slot
execute store result storage ht:args x int 1 run data get entity @e[tag=ht_target,limit=1] Pos[0] 1
execute store result storage ht:args y int 1 run data get entity @e[tag=ht_target,limit=1] Pos[1] 1
execute store result storage ht:args z int 1 run data get entity @e[tag=ht_target,limit=1] Pos[2] 1
data modify storage ht:args dim set from entity @e[tag=ht_target,limit=1] Dimension
# 1) 先锁定手持槽位，保证玩家看着的那枚一定被更新
execute store result storage ht:args n int 1 run data get entity @s SelectedItemSlot
function ht:compass/hand with storage ht:args
# 2) 手持不是指南针时再扫背包 0-35 + 副手；unless 守卫保证首个命中即停，避免多枚来回抢
execute unless data storage ht:args slot if data entity @s Inventory[{Slot:0b}].components."minecraft:custom_data".ht_compass run data modify storage ht:args slot set value "container.0"
execute unless data storage ht:args slot if data entity @s Inventory[{Slot:1b}].components."minecraft:custom_data".ht_compass run data modify storage ht:args slot set value "container.1"
execute unless data storage ht:args slot if data entity @s Inventory[{Slot:2b}].components."minecraft:custom_data".ht_compass run data modify storage ht:args slot set value "container.2"
execute unless data storage ht:args slot if data entity @s Inventory[{Slot:3b}].components."minecraft:custom_data".ht_compass run data modify storage ht:args slot set value "container.3"
execute unless data storage ht:args slot if data entity @s Inventory[{Slot:4b}].components."minecraft:custom_data".ht_compass run data modify storage ht:args slot set value "container.4"
execute unless data storage ht:args slot if data entity @s Inventory[{Slot:5b}].components."minecraft:custom_data".ht_compass run data modify storage ht:args slot set value "container.5"
execute unless data storage ht:args slot if data entity @s Inventory[{Slot:6b}].components."minecraft:custom_data".ht_compass run data modify storage ht:args slot set value "container.6"
execute unless data storage ht:args slot if data entity @s Inventory[{Slot:7b}].components."minecraft:custom_data".ht_compass run data modify storage ht:args slot set value "container.7"
execute unless data storage ht:args slot if data entity @s Inventory[{Slot:8b}].components."minecraft:custom_data".ht_compass run data modify storage ht:args slot set value "container.8"
execute unless data storage ht:args slot if data entity @s Inventory[{Slot:9b}].components."minecraft:custom_data".ht_compass run data modify storage ht:args slot set value "container.9"
execute unless data storage ht:args slot if data entity @s Inventory[{Slot:10b}].components."minecraft:custom_data".ht_compass run data modify storage ht:args slot set value "container.10"
execute unless data storage ht:args slot if data entity @s Inventory[{Slot:11b}].components."minecraft:custom_data".ht_compass run data modify storage ht:args slot set value "container.11"
execute unless data storage ht:args slot if data entity @s Inventory[{Slot:12b}].components."minecraft:custom_data".ht_compass run data modify storage ht:args slot set value "container.12"
execute unless data storage ht:args slot if data entity @s Inventory[{Slot:13b}].components."minecraft:custom_data".ht_compass run data modify storage ht:args slot set value "container.13"
execute unless data storage ht:args slot if data entity @s Inventory[{Slot:14b}].components."minecraft:custom_data".ht_compass run data modify storage ht:args slot set value "container.14"
execute unless data storage ht:args slot if data entity @s Inventory[{Slot:15b}].components."minecraft:custom_data".ht_compass run data modify storage ht:args slot set value "container.15"
execute unless data storage ht:args slot if data entity @s Inventory[{Slot:16b}].components."minecraft:custom_data".ht_compass run data modify storage ht:args slot set value "container.16"
execute unless data storage ht:args slot if data entity @s Inventory[{Slot:17b}].components."minecraft:custom_data".ht_compass run data modify storage ht:args slot set value "container.17"
execute unless data storage ht:args slot if data entity @s Inventory[{Slot:18b}].components."minecraft:custom_data".ht_compass run data modify storage ht:args slot set value "container.18"
execute unless data storage ht:args slot if data entity @s Inventory[{Slot:19b}].components."minecraft:custom_data".ht_compass run data modify storage ht:args slot set value "container.19"
execute unless data storage ht:args slot if data entity @s Inventory[{Slot:20b}].components."minecraft:custom_data".ht_compass run data modify storage ht:args slot set value "container.20"
execute unless data storage ht:args slot if data entity @s Inventory[{Slot:21b}].components."minecraft:custom_data".ht_compass run data modify storage ht:args slot set value "container.21"
execute unless data storage ht:args slot if data entity @s Inventory[{Slot:22b}].components."minecraft:custom_data".ht_compass run data modify storage ht:args slot set value "container.22"
execute unless data storage ht:args slot if data entity @s Inventory[{Slot:23b}].components."minecraft:custom_data".ht_compass run data modify storage ht:args slot set value "container.23"
execute unless data storage ht:args slot if data entity @s Inventory[{Slot:24b}].components."minecraft:custom_data".ht_compass run data modify storage ht:args slot set value "container.24"
execute unless data storage ht:args slot if data entity @s Inventory[{Slot:25b}].components."minecraft:custom_data".ht_compass run data modify storage ht:args slot set value "container.25"
execute unless data storage ht:args slot if data entity @s Inventory[{Slot:26b}].components."minecraft:custom_data".ht_compass run data modify storage ht:args slot set value "container.26"
execute unless data storage ht:args slot if data entity @s Inventory[{Slot:27b}].components."minecraft:custom_data".ht_compass run data modify storage ht:args slot set value "container.27"
execute unless data storage ht:args slot if data entity @s Inventory[{Slot:28b}].components."minecraft:custom_data".ht_compass run data modify storage ht:args slot set value "container.28"
execute unless data storage ht:args slot if data entity @s Inventory[{Slot:29b}].components."minecraft:custom_data".ht_compass run data modify storage ht:args slot set value "container.29"
execute unless data storage ht:args slot if data entity @s Inventory[{Slot:30b}].components."minecraft:custom_data".ht_compass run data modify storage ht:args slot set value "container.30"
execute unless data storage ht:args slot if data entity @s Inventory[{Slot:31b}].components."minecraft:custom_data".ht_compass run data modify storage ht:args slot set value "container.31"
execute unless data storage ht:args slot if data entity @s Inventory[{Slot:32b}].components."minecraft:custom_data".ht_compass run data modify storage ht:args slot set value "container.32"
execute unless data storage ht:args slot if data entity @s Inventory[{Slot:33b}].components."minecraft:custom_data".ht_compass run data modify storage ht:args slot set value "container.33"
execute unless data storage ht:args slot if data entity @s Inventory[{Slot:34b}].components."minecraft:custom_data".ht_compass run data modify storage ht:args slot set value "container.34"
execute unless data storage ht:args slot if data entity @s Inventory[{Slot:35b}].components."minecraft:custom_data".ht_compass run data modify storage ht:args slot set value "container.35"
execute unless data storage ht:args slot if data entity @s Inventory[{Slot:-106b}].components."minecraft:custom_data".ht_compass run data modify storage ht:args slot set value "weapon.offhand"
execute if data storage ht:args slot run function ht:compass/write with storage ht:args
tag @e[tag=ht_target] remove ht_target