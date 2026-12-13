# 初始化：建计分板 -> 先跑一遍 end_game 清干净 -> 置运行 -> 挂循环 -> 给在线玩家弹身份菜单
scoreboard objectives add ht.death deathCount
scoreboard objectives add ht.hunter.death.count dummy
scoreboard players set @a[tag=hunter] ht.hunter.death.count 0
scoreboard objectives add ht.seen dummy
scoreboard objectives add ht.kit dummy
scoreboard objectives add ht.c dummy
# ht.leave 统计玩家退出次数：退出时自动 +1，重进时与 ht.seenleave 出现差值 -> 判定为"新进入"
scoreboard objectives add ht.leave minecraft.custom:minecraft.leave_game
scoreboard objectives add ht.seenleave dummy
scoreboard objectives add ht.respawn minecraft.custom:minecraft.time_since_death
function ht:end_game
# /reload 后默认就是运行状态；要停局再手动调 /function ht:end_game
scoreboard players set #on ht.c 1
# 5 秒刷新一次，指针滞后 0.1 秒
schedule function ht:tick 3s replace
# end_game 已清掉 ht_joined，所以重载后所有在线玩家都会拿到菜单
execute as @a[tag=!ht_joined] run function ht:menu