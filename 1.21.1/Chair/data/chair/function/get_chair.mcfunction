execute if entity @e[distance=..1,type=interaction] run return 0

execute if block ~ ~-1 ~ #minecraft:stairs run summon interaction ~ ~-0.48 ~ {Tags:["sit"],height:0.5,width:0.9}

execute if block ~ ~ ~ #minecraft:stairs run summon interaction ~ ~ ~ {Tags:["sit"],height:0.5,width:0.9}

execute if block ~ ~ ~ #minecraft:slabs run summon interaction ~ ~ ~ {Tags:["sit"],height:0.5,width:0.9}
