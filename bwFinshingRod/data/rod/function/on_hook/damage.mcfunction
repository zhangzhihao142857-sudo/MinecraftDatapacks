#找到与鱼漂bobber_id相同player_id的玩家，并执行伤害
execute as @e[type=fishing_bobber,tag=hit] run scoreboard players operation @e id_check = @s id

execute as @e[type=fishing_bobber,tag=hit] at @s run scoreboard players operation @a[tag=has_bw_rod,tag=!victim] id_check -= @s id

execute as @p[scores={id_check=0},tag=has_bw_rod,tag=!victim] at @s run damage @a[tag=victim,limit=1] 0.01 player_attack by @s