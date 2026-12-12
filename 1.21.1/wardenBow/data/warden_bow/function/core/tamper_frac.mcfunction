# 剩余耐久比例(千分) = (max - damage) * k / max
scoreboard players operation #wb_frac wb.vec = #wb_max wb.vec
scoreboard players operation #wb_frac wb.vec -= #wb_dmg wb.vec
scoreboard players operation #wb_frac wb.vec *= #wb_k wb.vec
scoreboard players operation #wb_frac wb.vec /= #wb_max wb.vec
