title @a actionbar {"text":"数据包加载成功！","color":"green","bold":true}
scoreboard objectives add admin dummy
scoreboard players set SkyPigKing admin 5
scoreboard objectives add ban dummy
scoreboard players set SkyPigKing ban 0
scoreboard objectives add cutban dummy
scoreboard objectives add tmptime dummy
scoreboard objectives add tmptime2 dummy
# 创建得分目标
scoreboard objectives add pigball_score dummy
# 设置默认值为0
scoreboard players set #team_blue pigball_score 0
scoreboard players set #team_red pigball_score 0

scoreboard objectives add pigball_countdown dummy
scoreboard objectives add pigball_count dummy
scoreboard objectives add num dummy

# 创建计分板
scoreboard objectives add motion_x dummy
scoreboard objectives add motion_y dummy
scoreboard objectives add motion_z dummy

# 常量 #minus1 用于数值取反
scoreboard players set #minus1 motion_x -1
scoreboard players set #minus1 motion_y -1
scoreboard players set #minus1 motion_z -1
