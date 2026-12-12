# 卸载：清计分板、成就与残留 tag
scoreboard objectives remove wb.vec
advancement revoke @a only warden_bow:detect_shot
advancement revoke @a only warden_bow:detect_tamper
kill @e[type=minecraft:marker,tag=wb_dir]
tag @a remove wb_shooter
tag @e[type=#minecraft:arrows] remove wb_arrow
tellraw @a {"text":"[wardenBow] 运行时状态已清理，请删除数据包以移除配方与成就。","color":"yellow"}
