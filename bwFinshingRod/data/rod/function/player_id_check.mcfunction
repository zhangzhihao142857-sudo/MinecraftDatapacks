#统计当前在线玩家数量
scoreboard players set #current player_count 0
execute as @a at @s run scoreboard players add #current player_count 1

#如果玩家数量没有变化，直接跳过
execute if score #current player_count = #last player_count run return 0

#玩家数量发生变化，重置所有玩家ID
scoreboard players set @a[scores={id=1..}] id 0

#初始化递归计数器（从1开始）
scoreboard players set #next_id player_count 1

#开始递归分配ID
schedule function rod:scoreboard_for 1t append