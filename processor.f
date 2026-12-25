// Top module: pipelined_cpu

pipelined_cpu.v

// Fetch Stage
pipeline_fetch_stage.v
program_counter.v
instruction_memory.v
if_id_register.v

// Decode Stage
pipeline_decode_stage.v
instruction_decoder.v
cpu_control_decoder.v
control_unit.v
immediate_generator.v
register_file.v

// Hazard Detection
hazard_detection_unit.v

// ID/EX Pipeline Register
pipeline_id_ex_stage.v
id_ex_register.v

// Execute Stage
execute_stage.v
alu.v
forwarding_unit.v
branch_unit.v
branch_target_generator.v

// PC Selection
pc_next_selector.v

// EX/MEM Pipeline Register
pipeline_ex_mem_stage.v
ex_mem_register.v

// Memory Stage
pipeline_mem_stage.v
cpu_data_memory_stage.v
data_memory.v

// MEM/WB Pipeline Register
pipeline_mem_wb_stage.v
mem_wb_register.v

// Writeback Stage
writeback_mux.v