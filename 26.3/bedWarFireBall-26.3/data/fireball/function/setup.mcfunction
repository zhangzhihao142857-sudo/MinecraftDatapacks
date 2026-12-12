# BedWarFireBall (26.3) —— 一次性初始化（只在第一次加载时跑）
# 统计型记分项：记录玩家“使用诡异菌钓竿”的次数（右键空挥也算，见 MC-112991）
scoreboard objectives add fb_used minecraft.used:minecraft.warped_fungus_on_a_stick
data merge storage fireball:dir {init:1b}
