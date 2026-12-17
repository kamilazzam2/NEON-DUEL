# Run AFTER opening/validating the real system.bd in the user's Vivado project.
# Does not create a fictional BD, build, commit, or push anything.
if {[current_bd_design -quiet] ne "system"} {error "Open the real system.bd first."}
set repo_root [file normalize [file join [file dirname [info script]] ../..]]
set bd_dir [file join $repo_root hardware bd]
file mkdir $bd_dir
validate_bd_design
save_bd_design
set matches [get_files -quiet */system.bd]
if {[llength $matches] != 1} {error "Expected exactly one system.bd; found: $matches"}
set bd_source [file normalize [lindex $matches 0]]
set bd_dest [file join $bd_dir system.bd]
if {$bd_source ne $bd_dest} {file copy -force $bd_source $bd_dest}
write_bd_tcl -force [file join $bd_dir system_bd.tcl]
set fh [open [file join $bd_dir board_profile.txt] w]
puts $fh "BOARD_PART=[get_property BOARD_PART [current_project]]"
puts $fh "PART=[get_property PART [current_project]]"
puts $fh "VIVADO=[version -short]"
puts $fh "TOP=[get_property top [get_filesets sources_1]]"
close $fh
puts "Exported system.bd, system_bd.tcl, board_profile.txt. Review paths and commit these actual files separately."
