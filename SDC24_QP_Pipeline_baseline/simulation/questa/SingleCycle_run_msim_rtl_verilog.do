transcript on
if {[file exists rtl_work]} {
	vdel -lib rtl_work -all
}
vlib rtl_work
vmap work rtl_work

vlog -vlog01compat -work work +incdir+D:/SDC24_QP_Pipeline_baseline {D:/SDC24_QP_Pipeline_baseline/testbench.v}
vlog -vlog01compat -work work +incdir+D:/SDC24_QP_Pipeline_baseline {D:/SDC24_QP_Pipeline_baseline/processor.v}
vlog -vlog01compat -work work +incdir+D:/SDC24_QP_Pipeline_baseline {D:/SDC24_QP_Pipeline_baseline/registerFile.v}
vlog -vlog01compat -work work +incdir+D:/SDC24_QP_Pipeline_baseline {D:/SDC24_QP_Pipeline_baseline/controlUnit.v}
vlog -vlog01compat -work work +incdir+D:/SDC24_QP_Pipeline_baseline {D:/SDC24_QP_Pipeline_baseline/ALU.v}
vlog -vlog01compat -work work +incdir+D:/SDC24_QP_Pipeline_baseline {D:/SDC24_QP_Pipeline_baseline/signextender.v}
vlog -vlog01compat -work work +incdir+D:/SDC24_QP_Pipeline_baseline {D:/SDC24_QP_Pipeline_baseline/programCounter.v}
vlog -vlog01compat -work work +incdir+D:/SDC24_QP_Pipeline_baseline {D:/SDC24_QP_Pipeline_baseline/mux2x1.v}
vlog -vlog01compat -work work +incdir+D:/SDC24_QP_Pipeline_baseline {D:/SDC24_QP_Pipeline_baseline/adder.v}
vlog -vlog01compat -work work +incdir+D:/SDC24_QP_Pipeline_baseline {D:/SDC24_QP_Pipeline_baseline/ANDGate.v}
vlog -vlog01compat -work work +incdir+D:/SDC24_QP_Pipeline_baseline {D:/SDC24_QP_Pipeline_baseline/instructionMemory.v}
vlog -vlog01compat -work work +incdir+D:/SDC24_QP_Pipeline_baseline {D:/SDC24_QP_Pipeline_baseline/dataMemory.v}
vlog -vlog01compat -work work +incdir+D:/SDC24_QP_Pipeline_baseline {D:/SDC24_QP_Pipeline_baseline/pipeline.v}
vlog -vlog01compat -work work +incdir+D:/SDC24_QP_Pipeline_baseline {D:/SDC24_QP_Pipeline_baseline/mux4x1.v}
vlog -vlog01compat -work work +incdir+D:/SDC24_QP_Pipeline_baseline {D:/SDC24_QP_Pipeline_baseline/comparetor.v}
vlog -vlog01compat -work work +incdir+D:/SDC24_QP_Pipeline_baseline {D:/SDC24_QP_Pipeline_baseline/forwarding_unit.v}
vlog -vlog01compat -work work +incdir+D:/SDC24_QP_Pipeline_baseline {D:/SDC24_QP_Pipeline_baseline/hazard_detection_unit.v}
vlog -vlog01compat -work work +incdir+D:/SDC24_QP_Pipeline_baseline {D:/SDC24_QP_Pipeline_baseline/ZeroExtend.v}
vlog -vlog01compat -work work +incdir+D:/SDC24_QP_Pipeline_baseline {D:/SDC24_QP_Pipeline_baseline/BranchPredictor.v}

vlog -vlog01compat -work work +incdir+D:/SDC24_QP_Pipeline_baseline {D:/SDC24_QP_Pipeline_baseline/testbench.v}

vsim -t 1ps -L altera_ver -L lpm_ver -L sgate_ver -L altera_mf_ver -L altera_lnsim_ver -L fiftyfivenm_ver -L rtl_work -L work -voptargs="+acc"  testbench

add wave *
view structure
view signals
run -all
