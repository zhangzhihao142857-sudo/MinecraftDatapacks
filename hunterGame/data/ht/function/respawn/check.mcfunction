# 玩家死亡时会从世界里移除，@a 选不到；所以只比对 deathCount，把差值记成"待补装"
execute unless score @s ht.seen = @s ht.death run scoreboard players set @s ht.kit 1
execute unless score @s ht.seen = @s ht.death run scoreboard players operation @s ht.seen = @s ht.death