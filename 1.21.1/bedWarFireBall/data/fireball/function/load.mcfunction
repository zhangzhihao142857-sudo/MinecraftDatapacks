# BedWarFireBall —— 加载
# 方向计算需要世界原点 0,0,0 所在区块被强加载（那里只是用来“量”方向的参照点）
forceload add 0 0
execute in minecraft:the_nether run forceload add 0 0
execute in minecraft:the_end run forceload add 0 0
data merge storage fireball:dir {vector:[0.0d,0.0d,0.0d]}