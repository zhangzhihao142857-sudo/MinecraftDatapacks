# 剩余耐久比例(千分) = (max - damage) * k / max
scoreboard players operation #wb_frac wb.vec = #wb_max wb.vec
scoreboard players operation #wb_frac wb.vec -= #wb_dmg wb.vec
scoreboard players operation #wb_frac wb.vec *= #wb_k wb.vec
scoreboard players operation #wb_frac wb.vec /= #wb_max wb.vec
# 26.3 的 set_damage 只吃 ContextFloatProvider，比例必须先落到命令存储
execute store result storage warden_bow:wear frac float 0.001 run scoreboard players get #wb_frac wb.vec
