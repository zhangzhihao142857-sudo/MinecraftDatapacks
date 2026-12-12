# BedWarFireBall (26.3) —— 发一颗火球道具
# 载体用诡异菌钓竿：只有钓竿类物品“右键空挥也会累加 minecraft.used 统计”（MC-112991，官方 Won't Fix）
# !minecraft:max_damage 去掉耐久 -> 无耐久条、可 64 堆叠；item_model 让它显示成火焰弹
give @s minecraft:warped_fungus_on_a_stick[minecraft:max_stack_size=64,!minecraft:max_damage,minecraft:item_model="minecraft:fire_charge",minecraft:custom_data={bw_fireball:true},minecraft:custom_name="火球",minecraft:lore=["右键发射恶魂火球，爆炸的火焰会被自动清掉"]]
