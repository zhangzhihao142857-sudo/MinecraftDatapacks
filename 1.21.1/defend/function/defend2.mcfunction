advancement revoke @s only defend:ban2
clear @s[tag=ban] #defend:banitem2
execute unless entity @s[scores={admin=2},gamemode=creative] run return 0
execute if entity @s run tellraw @s {"text":"你无权限使用该物品","color":"red","bold":true}
scoreboard players add @s ban 1
clear @s #defend:banitem2
execute unless entity @s[scores={ban=10..}] run return 0
tag @s add ban
function defend:ban
