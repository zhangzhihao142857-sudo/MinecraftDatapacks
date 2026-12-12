gamemode adventure @s
tellraw @a[scores={admin=4..}] [{"selector":"@s"},{"text":"已被封禁","color":"red","bold":true}]
tellraw @s[scores={admin=4..}] [{"text":"你已被封禁","color":"red","bold":true}]
scoreboard players set @s cutban 10
execute as @s[tag=ban] run function defend:bantime