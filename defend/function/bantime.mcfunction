
execute as @a[tag=ban,scores={ban=1..}] run title @s actionbar {"text":"","extra":[{"text":"封禁剩余时间: ","color":"yellow"},{"score":{"name":"@s","objective":"cutban"},"color":"gold"},{"text":" 秒","color":"yellow"}]}
scoreboard players remove @a cutban 1
execute as @a[tag=ban] run execute unless score @s cutban matches -1 run schedule function defend:bantime 1s replace
execute unless entity @a[tag=ban,scores={cutban=..-1}] run return 0
execute as @a[tag=ban,scores={cutban=..-1}] at @s run title @s actionbar {"text":"你已解除封禁","color":"green","bold":true}
execute as @a[tag=ban,scores={cutban=..-1}] at @s run gamemode creative @s
execute as @a[tag=ban,scores={cutban=..-1}] at @s run tellraw @a[scores={admin=4..}] [{"selector":"@s"},{"text":"已解封","color":"green","bold":true}]
execute as @a[tag=ban,scores={cutban=..-1}] at @s run scoreboard players set @s ban 0
execute as @a[tag=ban,scores={cutban=..-1}] at @s run tag @s remove ban
