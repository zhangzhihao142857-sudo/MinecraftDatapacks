advancement revoke @s only defend:ban3
clear @s[tag=ban] #defend:banitem3
execute unless entity @s[scores={admin=..3}] run return 0
execute if entity @s run tellraw @s [{"text":"你无权限使用","color":"yellow","bold":true},{"text":"管理员物品","color":"red"}]
scoreboard players add @s ban 1
clear @s #defend:banitem3
execute unless entity @s[scores={ban=10..}] run return 0
tag @s add ban
function defend:ban
