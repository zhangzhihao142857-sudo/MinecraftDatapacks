# BedWarFireBall (26.3) —— 加载
# 火球（恶魂火球）不破坏方块、不点火：仍会伤害和击退实体
# 注意这是全局开关，苦力怕/末影水晶等也一起失效；不需要就删掉这一行
gamerule mob_griefing false

# 方向计算需要世界原点 0,0,0 所在区块被强加载（那里只是用来“量”方向的参照点）
forceload add 0 0
execute in minecraft:the_nether run forceload add 0 0
execute in minecraft:the_end run forceload add 0 0
data merge storage fireball:dir {vector:[0.0d,0.0d,0.0d]}
# 记分项只在第一次加载时建，避免 /reload 刷“objective 已存在”
execute unless data storage fireball:dir init run function fireball:setup