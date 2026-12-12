
set PDK_DIR "/home/stic16/Synopsys/PDKs/NanGate45-Synopsys-Enablement/NanGate45"
set WORK_DIR "/home/stic16/Synopsys/project/Akshaya/3_physical_design"

file mkdir $WORK_DIR
cd $WORK_DIR

file delete -force nangate45_ws
file delete -force /home/stic16/Synopsys/PDKs/nangate45.ndm

set_app_options -as_user_default -name lib.logic_model.auto_remove_timing_only_designs -value true

create_workspace -flow normal -technology $PDK_DIR/tf/NangateOpenCellLibrary.tf nangate45_ws

set_app_options -name lib.logic_model.auto_remove_timing_only_designs -value true

read_db $PDK_DIR/db/NangateOpenCellLibrary_typical.db
read_lef $PDK_DIR/lef/NangateOpenCellLibrary.macro.mod.lef

check_workspace

commit_workspace -force -output /home/stic16/Synopsys/PDKs/nangate45.ndm

puts "--- NDM CREATED SUCCESSFULLY ---"

exit


