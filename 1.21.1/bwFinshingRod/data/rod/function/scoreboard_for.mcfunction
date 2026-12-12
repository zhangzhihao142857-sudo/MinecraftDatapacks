#为下一个ID为0的玩家分配当前计数器值
execute as @a[scores={id=0},limit=1] run scoreboard players operation @s id = #next_id player_count

#计数器+1
scoreboard players operation #next_id player_count += #one const

#如果还有玩家ID为0，继续递归分配
execute if entity @a[scores={id=0}] run schedule function rod:scoreboard_for 1t append

#所有玩家分配完成，更新last计数
scoreboard players operation #last player_count = #current player_count