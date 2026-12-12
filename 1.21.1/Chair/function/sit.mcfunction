advancement revoke @s only chair:sit
execute as @e[type=interaction,tag=sit] at @s on target run ride @s mount @n[type=interaction,tag=sit,distance=..0.1]
execute as @e[type=interaction,tag=sit] if data entity @s interaction run data remove entity @s interaction
