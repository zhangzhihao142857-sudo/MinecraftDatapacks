# BedWarFireBall (26.3) —— 玩家右键了（as 玩家 / at 玩家）
# 只有手里拿的是我们的火球才发射（同一记分项也统计普通钓竿，必须二次校验）
execute if items entity @s weapon.mainhand minecraft:warped_fungus_on_a_stick[minecraft:custom_data~{bw_fireball:true}] run function fireball:fire_one
