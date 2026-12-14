execute as @a[tag=runner] at @s run tellraw @a [{"text":"[Hunter Game] ","color":"gray"},{"text":"Runner ","color":"red","bold":true},{"selector":"@s","color":"green","bold":true},{"text":" died. Death count: ","color":"red","bold":true},{"score":{"name":"@s","objective":"ht.death"},"color":"yellow","bold":true}]

execute as @a[tag=hunter] at @s run tellraw @a [{"text":"[Hunter Game] ","color":"gray"},{"text":"Hunter ","color":"red","bold":true},{"selector":"@s","color":"#e19b0f","bold":true},{"text":" ===>Death count: ","color":"red","bold":true},{"score":{"name":"@s","objective":"ht.death"},"color":"yellow","bold":true}]

execute as @a[tag=hunter] at @s run playsound minecraft:ui.toast.challenge_complete master @s ~ ~ ~ 1 1
execute as @a[tag=hunter] at @s run particle minecraft:totem_of_undying ~ ~1 ~ 2 2 2 0.05 100 normal
execute as @a[tag=hunter] at @s run summon minecraft:firework_rocket ~ ~ ~ {LifeTime:25,FireworksItem:{id:"minecraft:firework_rocket",count:10,components:{"minecraft:fireworks":{flight_duration:1,explosions:[{shape:"star",colors:[16711680,16776960,65280],has_trail:true,has_twinkle:true}]}}}}

schedule function ht:respawn/firework 0.3s append
schedule function ht:respawn/firework 0.6s append
schedule function ht:respawn/firework 0.9s append
schedule function ht:respawn/firework 1.2s append
schedule function ht:respawn/firework 1.5s append
schedule function ht:respawn/firework 1.8s append
schedule function ht:respawn/firework 2.1s append
schedule function ht:respawn/firework 2.4s append


execute as @a[tag=hunter] run effect give @s minecraft:resistance 10 4 true

schedule function ht:end_game 2.5s append