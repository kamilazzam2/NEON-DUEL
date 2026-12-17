# Vivado Tcl Console, open project with all source and testbench files added.
# Simulation only; does not perform synthesis, implementation, programming or push.
if {[current_project -quiet] eq ""} {error "Open the Vivado project first."}
set old_sim_top [get_property top [get_filesets sim_1]]
foreach tb {tb_move_logic tb_ai_bot tb_neon_duel} {
    catch {close_sim}
    set_property top $tb [get_filesets sim_1]
    update_compile_order -fileset sim_1
    launch_simulation -mode behavioral
    run 2 ms
    puts "Inspect $tb transcript: require its completion message and Total error = 0; any ERROR means failure."
    close_sim
}
if {$old_sim_top ne ""} {set_property top $old_sim_top [get_filesets sim_1]}
