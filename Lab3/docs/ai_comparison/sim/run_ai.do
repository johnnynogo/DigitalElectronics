# run_ai.do - compile and simulate the AI-generated VGA controller
# Usage (from docs/ai_comparison/sim):  vsim -do run_ai.do

if {[file exists work]} { vdel -lib work -all }
vlib work
vmap work work

vcom -93 ../rtl/vga_sync_ai.vhd
vcom -93 ../rtl/vga_pattern_ai.vhd
vcom -93 ../rtl/vga_top_ai.vhd
vcom -93 ../tb/tb_vga_top_ai.vhd

vsim -t 1ps work.tb_vga_top_ai

add wave -divider "Board"
add wave /tb_vga_top_ai/clk
add wave /tb_vga_top_ai/key
add wave /tb_vga_top_ai/sw
add wave -divider "VGA"
add wave /tb_vga_top_ai/vga_clk
add wave /tb_vga_top_ai/hs
add wave /tb_vga_top_ai/vs
add wave /tb_vga_top_ai/blank_n
add wave -radix hex /tb_vga_top_ai/r
add wave -radix hex /tb_vga_top_ai/g
add wave -radix hex /tb_vga_top_ai/b
add wave -divider "Internal"
add wave -radix unsigned /tb_vga_top_ai/dut/u_sync/h_cnt
add wave -radix unsigned /tb_vga_top_ai/dut/u_sync/v_cnt
add wave -radix unsigned /tb_vga_top_ai/dut/x_s
add wave -radix unsigned /tb_vga_top_ai/dut/y_s
add wave /tb_vga_top_ai/dut/video_on_s

run 38 ms
wave zoom full