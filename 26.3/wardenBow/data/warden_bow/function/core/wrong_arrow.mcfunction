# 非回响之箭：不触发，只提示
tag @e[type=#minecraft:arrows] remove wb_arrow
tag @e[type=#minecraft:arrows] remove wb_echo
title @s actionbar {"text":"这支箭没有引起回响……需要「回响之箭」","color":"aqua"}
playsound minecraft:block.note_block.bass master @s ~ ~ ~ 0.35 0.6
