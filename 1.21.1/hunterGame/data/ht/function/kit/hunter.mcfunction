clear @s minecraft:compass[minecraft:custom_data={ht_compass:true}]
give @s minecraft:compass[minecraft:custom_data={ht_compass:true},minecraft:item_name='{"text":"Hunter Compass","color":"red","italic":false}',minecraft:lore=['{"text":"Points to the nearest runner","color":"gray","italic":false}'],minecraft:enchantment_glint_override=true]
scoreboard players set @s ht.kit 0
title @s actionbar {"text":"Respawned - compass restored","color":"red"}