advancement revoke @s only frame:set_trigger
execute if entity @n[type=item_frame] run execute as @n[type=item_frame,distance=..5] at @s run data modify entity @s Invisible set value 1b