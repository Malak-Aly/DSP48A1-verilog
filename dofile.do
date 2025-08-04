vlib work 
vlog Trial2.v GrayMux.v DSP48A1_tb.v
vsim -voptargs=+acc work.DSP48A1_tb
add wave * 
run -all 
#quit -sim 