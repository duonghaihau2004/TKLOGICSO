transcript on
if {[file exists rtl_work]} {
	vdel -lib rtl_work -all
}
vlib rtl_work
vmap work rtl_work

vlog -vlog01compat -work work +incdir+G:/quatus/BTL {G:/quatus/BTL/hamming_encoder.v}

vlog -vlog01compat -work work +incdir+G:/quatus/BTL {G:/quatus/BTL/tb_full_system.v}
vlog -vlog01compat -work work +incdir+G:/quatus/BTL {G:/quatus/BTL/uart_rx.v}
vlog -vlog01compat -work work +incdir+G:/quatus/BTL {G:/quatus/BTL/uart_tx.v}
vlog -vlog01compat -work work +incdir+G:/quatus/BTL {G:/quatus/BTL/hamming_decoder.v}
vlog -vlog01compat -work work +incdir+G:/quatus/BTL {G:/quatus/BTL/hamming_encoder.v}

vsim -t 1ps -L altera_ver -L lpm_ver -L sgate_ver -L altera_mf_ver -L altera_lnsim_ver -L fiftyfivenm_ver -L rtl_work -L work -voptargs="+acc"  tb_full_system

add wave *
view structure
view signals
run -all
