# 成就回调：执行者 = 射箭玩家
advancement revoke @s only warden_bow:detect_shot
execute if score #wb_debug wb.vec matches 2 run tellraw @a {"text":"[WB] ① 触发器命中：监守者之弓耐久 -1","color":"gray"}
function warden_bow:core/fire
