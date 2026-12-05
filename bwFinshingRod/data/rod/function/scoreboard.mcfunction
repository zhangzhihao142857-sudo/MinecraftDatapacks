#初始化鱼竿使用分数
scoreboard objectives add rod minecraft.used:minecraft.fishing_rod
scoreboard players set @a rod 0
scoreboard objectives add id dummy
scoreboard players set @e id 0
scoreboard objectives add id_check dummy
scoreboard players set @a id_check 0
scoreboard objectives add player_count dummy
scoreboard players set #current player_count 0
scoreboard players set #last player_count 0
scoreboard objectives add tmp dummy
scoreboard objectives add const dummy
scoreboard players set #one const 1
