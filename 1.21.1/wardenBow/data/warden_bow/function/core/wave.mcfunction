# 递归推进：每层前移 1 格，共 #wb_range 格
function warden_bow:core/wave_point
scoreboard players add #wb_len wb.vec 1
execute if score #wb_len wb.vec < #wb_range wb.vec positioned ^ ^ ^1 run function warden_bow:core/wave
