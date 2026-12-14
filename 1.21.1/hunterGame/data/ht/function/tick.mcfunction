# 每 2 刻：新玩家弹菜单 -> 死亡检测 -> 重生补装 -> 指南针刷新
schedule function ht:tick 3s replace
# 没选过身份、且 leave_game 计数变了（= 刚进入世界）才弹一次
execute as @a[tag=!ht_joined] unless score @s ht.leave = @s ht.seenleave run function ht:menu
execute if score #on ht.c matches 0 run return fail
#死亡状态刷新检测
execute as @a[tag=hunter] run function ht:respawn/check
# 重生指南针给予
execute as @a[tag=hunter,scores={ht.kit=1..}] run function ht:respawn/apply
# 指南针刷新
execute as @a[tag=hunter] at @s run function ht:compass/track
# runner 死亡检测
execute as @a[tag=runner] if score @s ht.death matches 1.. run function ht:respawn/runner_die
