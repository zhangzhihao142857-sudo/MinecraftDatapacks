# BedWarEgg (26.3) —— 卸载前清理
function bw_egg:rm_obj {name:"bw_idx"}
function bw_egg:rm_obj {name:"bw_cid"}
function bw_egg:rm_obj {name:"bw_ax"}
function bw_egg:rm_obj {name:"bw_cd"}
function bw_egg:rm_obj {name:"bw_k"}
function bw_egg:rm_obj {name:"bw_seen"}
function bw_egg:rm_obj {name:"bw_use"}
function bw_egg:rm_obj {name:"bw_gate"}

kill @e[type=minecraft:marker,tag=bw.seg]
kill @e[type=minecraft:marker,tag=bw.front]
kill @e[type=minecraft:marker,tag=bw.tmp]
kill @e[type=minecraft:marker,tag=bw.tmp2]
advancement revoke @a only bw_egg:consume_bridge
tag @a remove bw_pending
tag @a remove bw_owner
tag @a remove bw_stab
tag @a remove bw_stab2
data remove storage bw_egg:cfg init
data remove storage bw_egg:cfg v3
data remove storage bw_egg:cfg s5
data remove storage bw_egg:cfg s6
data remove storage bw_egg:cfg s7
data remove storage bw_egg:cfg s8
data remove storage bw_egg:cfg s9
data remove storage bw_egg:cfg s10
data remove storage bw_egg:cfg s11
data remove storage bw_egg:cfg s12
data remove storage bw_egg:cfg s13
data remove storage bw_egg:cfg s14
data remove storage bw_egg:cfg s15
data remove storage bw_egg:cfg s16
data remove storage bw_egg:cfg s17
data remove storage bw_egg:cfg s18
data remove storage bw_egg:cfg s19
data remove storage bw_egg:cfg s20
data remove storage bw_egg:cfg s21
data merge storage bw_egg:dbg {on:0b}