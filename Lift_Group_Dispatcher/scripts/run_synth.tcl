
remove_design -designs

# Define PDK directory
set PDK_DIR "/home/stic16/Synopsys/PDKs/NanGate45-Synopsys-Enablement/NanGate45"

# Set application variables
set_app_var search_path [list . $PDK_DIR/db $PDK_DIR/lib]

# Target library with full path
set_app_var target_library [list $PDK_DIR/db/NangateOpenCellLibrary_typical.db]

# Link library with full path
set_app_var link_library [list * $PDK_DIR/db/NangateOpenCellLibrary_typical.db dw_foundation.sldb]

# Synthetic library
set_app_var synthetic_library [list dw_foundation.sldb]

# Read Verilog source
read_file -format verilog /home/stic16/Synopsys/project/Akshaya/rtl/lift_group_dispatcher.v

# Set top module
current_design lift_group_dispatcher

# Timing constraints
create_clock -name virt_clk -period 5.0
set_input_delay  0.5 -clock virt_clk [all_inputs]
set_output_delay 0.5 -clock virt_clk [all_outputs]

# Link and compile
link
check_design
compile

# Create report directory
file mkdir /home/stic16/Synopsys/project/Akshaya/2_synthesis/lift_group_dispatcher_report

# Write synthesized netlist
write -format verilog -hierarchy -output /home/stic16/Synopsys/project/Akshaya/2_synthesis/lift_group_dispatcher_report/netlist.v

# Write SDC
write_sdc /home/stic16/Synopsys/project/Akshaya/2_synthesis/lift_group_dispatcher_report/constraints.sdc

# Generate reports
report_area > /home/stic16/Synopsys/project/Akshaya/2_synthesis/lift_group_dispatcher_report/li.area

report_timing > /home/stic16/Synopsys/project/Akshaya/2_synthesis/lift_group_dispatcher_report/li.timing

report_power > /home/stic16/Synopsys/project/Akshaya/2_synthesis/lift_group_dispatcher_report/li.power

puts "--- SYNTHESIS COMPLETED SUCCESSFULLY ---"

exit

