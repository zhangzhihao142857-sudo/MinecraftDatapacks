#检查并且标记手持BW鱼竿的玩家
execute as @a if predicate rod:has_bw_rod run tag @s add has_bw_rod
#删除所有没有手持BW鱼竿玩家标签
execute as @a unless predicate rod:has_bw_rod run tag @s remove has_bw_rod
#将p标记玩家的分数id复制给鱼漂
execute as @a[tag=has_bw_rod] at @s run scoreboard players operation @e[type=fishing_bobber,distance=..5,tag=!id_set,limit=1] id = @s id
#标记已设置id的鱼漂
execute as @a[tag=has_bw_rod] at @s run execute as @e[type=fishing_bobber,distance=..5,tag=!id_set,limit=1] run tag @s add id_set
#标记起床鱼竿的鱼漂
execute as @a[tag=has_bw_rod] at @s run tag @e[type=fishing_bobber,distance=..5,scores={id=1..}] add bw_bobber
tag @e[tag=bw_bobber,type=fishing_bobber] add hit
#鱼竿执行伤害
execute if entity @e[type=fishing_bobber,tag=hit,scores={id=1..}] run function rod:on_hook
#重置玩家鱼竿使用（仅当没有起床鱼竿的鱼漂时）
execute unless entity @e[type=fishing_bobber,tag=bw_bobber] run scoreboard players set @a rod 0