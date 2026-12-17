# Run in Vivado Tcl Console after opening a project with the CORRECT board preset:
# set NEON_BOARD zybo_original ;# OR zybo_z7_10
# source C:/path/NEON-DUEL/hardware/scripts/add_sources.tcl
# Adds source files ONLY. Does not build or claim the complete BD is available.
if {![info exists NEON_BOARD] || $NEON_BOARD ni {zybo_original zybo_z7_10}} {
    error "Set NEON_BOARD to zybo_original or zybo_z7_10 first."
}
if {[current_project -quiet] eq ""} {error "Open a Vivado project first."}
set repo_root [file normalize [file join [file dirname [info script]] ../..]]
set board_part [get_property BOARD_PART [current_project]]
if {$NEON_BOARD eq "zybo_original"} {
    if {![string match "*:zybo:*" $board_part]} {error "Project board preset is not ZYBO original: $board_part"}
} else {
    if {![string match "*:zybo-z7-10:*" $board_part]} {error "Project board preset is not Zybo Z7-10: $board_part"}
}
set chosen_xdc [file join $repo_root hardware constraints ${NEON_BOARD}.xdc]
foreach existing [get_files -quiet -of_objects [get_filesets constrs_1]] {
    if {[file normalize $existing] ne $chosen_xdc} {
        error "Another constraint file is active: $existing. Review it before adding this profile."
    }
}
set ordered {duel_pkg move_logic btn_conditioner speed_timer arena_ram ai_bot duel_controller rgb_status neon_duel}
foreach module $ordered {
    set f [file join $repo_root hardware src ${module}.vhd]
    if {![llength [get_files -quiet $f]]} {add_files -fileset sources_1 -norecurse $f}
}
foreach tb {tb_move_logic tb_ai_bot tb_neon_duel} {
    set f [file join $repo_root hardware sim ${tb}.vhd]
    if {![llength [get_files -quiet $f]]} {add_files -fileset sim_1 -norecurse $f}
}
if {![llength [get_files -quiet $chosen_xdc]]} {add_files -fileset constrs_1 -norecurse $chosen_xdc}
update_compile_order -fileset sources_1
update_compile_order -fileset sim_1
puts "Sources added. Finish PS/AXI Block Design, create system_wrapper, and set it as top BEFORE synthesis."
