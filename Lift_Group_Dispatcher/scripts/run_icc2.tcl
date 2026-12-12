set PDK_DIR "/home/stic16/Synopsys/PDKs/NanGate45-Synopsys-Enablement/NanGate45"

set PROJ_DIR "/home/stic16/Synopsys/project/Akshaya"


set REF_LIB "/home/stic16/Synopsys/PDKs/nangate45.ndm"


set DESIGN_LIB "$PROJ_DIR/3_physical_design/lift_group_dispatcher_lib"
set OUT_DIR "$PROJ_DIR/3_physical_design/lift_group_dispatcher_report"

set TECH_FILE "$PDK_DIR/tf/NangateOpenCellLibrary.tf"


file mkdir "$PROJ_DIR/3_physical_design"
file mkdir $OUT_DIR


file delete -force $DESIGN_LIB

create_lib -technology $TECH_FILE \
    -ref_libs [list $REF_LIB] $DESIGN_LIB

read_verilog "$PROJ_DIR/2_synthesis/lift_group_dispatcher_report/netlist.v"

current_design group_dispatcher
link_block

read_sdc "$PROJ_DIR/2_synthesis/lift_group_dispatcher_report/constraints.sdc"


set TLUPLUS_MAX "$PDK_DIR/tlup/NangateOpenCellLibrary.tlup"
set TLUPLUS_MAP "$PDK_DIR/tlup/NangateOpenCellLibrary.layermap"

read_parasitic_tech -tlup $TLUPLUS_MAX \
    -layermap $TLUPLUS_MAP -name max_tlup

set_parasitic_parameters \
    -early_spec max_tlup \
    -late_spec max_tlup


catch {
    set_attribute [get_layers {metal1 metal3 metal5 metal7 metal9}] \
        routing_direction horizontal
}

catch {
    set_attribute [get_layers {metal2 metal4 metal6 metal8 metal10}] \
        routing_direction vertical
}


initialize_floorplan -core_utilization 0.6 -core_offset {5 5 5 5}

create_net -power VDD
create_net -ground VSS

connect_pg_net -net VDD [get_pins -hierarchical "*/VDD"]
connect_pg_net -net VSS [get_pins -hierarchical "*/VSS"]

create_pg_ring_pattern core_ring_pat \
    -horizontal_layer metal5 \
    -horizontal_width 0.4 \
    -horizontal_spacing 0.4 \
    -vertical_layer metal6 \
    -vertical_width 0.4 \
    -vertical_spacing 0.4 \
    -corner_bridge true

set_pg_strategy core_ring_strat \
    -core \
    -pattern {{name: core_ring_pat} {nets: {VDD VSS}} {offset: {1.0 1.0}}} \
    -extension {{stop: design_boundary_and_generate_pin}}

compile_pg -strategies core_ring_strat



create_pg_std_cell_conn_pattern std_rail_pat \
    -layers {metal1}

set_pg_strategy std_rail_strat \
    -core \
    -pattern {{name: std_rail_pat} {nets: {VDD VSS}}}

compile_pg -strategies std_rail_strat


connect_pg_net -automatic


place_pins -self

place_opt

route_auto

save_block -as lift_group_dispatcher_routed


write_verilog "$OUT_DIR/lift_group_dispatcher_routed.v"

write_sdf "$OUT_DIR/lift_group_dispatcher_routed.sdf"

write_gds "$OUT_DIR/lift_group_dispatcher.gds"

report_qor > "$OUT_DIR/qor.rpt"

report_timing > "$OUT_DIR/timing.rpt"

report_power > "$OUT_DIR/power.rpt"

check_routes -open_net true > "$OUT_DIR/drc.rpt"

check_lvs > "$OUT_DIR/lvs.rpt"

puts "LIFT GROUP DISPATCHER PLACE & ROUTE FLOW FINISHED"


exit

