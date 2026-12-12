# BedWarEgg (26.3) —— 建立记分项
scoreboard objectives add bw_idx dummy
scoreboard objectives add bw_cid dummy
scoreboard objectives add bw_ax dummy
scoreboard objectives add bw_cd dummy
scoreboard objectives add bw_k dummy

# 触发改为进度触发器，旧的统计口径全部废弃
function bw_egg:rm_obj {name:"bw_use"}
function bw_egg:rm_obj {name:"bw_seen"}
function bw_egg:rm_obj {name:"bw_cnt"}
function bw_egg:rm_obj {name:"bw_arm"}
function bw_egg:rm_obj {name:"bw_len"}
function bw_egg:rm_obj {name:"bw_gate"}

scoreboard players set #neg bw_k -1

# 调试默认关
data merge storage bw_egg:dbg {on:0b}

tag @a remove bw_pending
kill @e[type=minecraft:marker,tag=bw.seg]
kill @e[type=minecraft:marker,tag=bw.front]
kill @e[type=minecraft:marker,tag=bw.tmp]
kill @e[type=minecraft:marker,tag=bw.tmp2]

data merge storage bw_egg:cfg {init:1b,v3:1b,s21:1b}