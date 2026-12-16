# Power grid for a tile with the hardened eFPGA macro, using Metal1-Metal4 only.
#
# The macro's supply stripes are vertical Metal4, like the tile's own power pins,
# so pdngen cannot connect them. This script lets pdngen draw the standard cell
# rails and stripes, then adds:
#   - Metal3 VPWR/VGND bars below and above the macro
#   - Metal4 links from every macro supply stripe to those bars
#   - tile power pins on the full-height Metal4 stripes beside the macro

source $::env(SCRIPTS_DIR)/openroad/common/set_global_connections.tcl
set_global_connections

set_voltage_domain -name CORE -power $::env(VDD_NET) -ground $::env(GND_NET)

# No -pins here: pins are added below, on full-height stripes only.
define_pdn_grid -name stdcell_grid -starts_with POWER -voltage_domain CORE

# Three stripe pairs on each side, none over the macro. Offsets are from the
# left edge of the core, and assume the macro is at x = 171.36.
foreach offset {10 1577} {
    add_pdn_stripe -grid stdcell_grid \
        -layer $::env(PDN_VERTICAL_LAYER) \
        -width $::env(PDN_VWIDTH) \
        -spacing $::env(PDN_VSPACING) \
        -pitch $::env(PDN_VPITCH) \
        -offset $offset \
        -number_of_straps 3 \
        -starts_with POWER \
        -extend_to_core_ring
}

add_pdn_stripe -grid stdcell_grid -layer $::env(PDN_RAIL_LAYER) \
    -width $::env(PDN_RAIL_WIDTH) -followpins
add_pdn_connect -grid stdcell_grid \
    -layers "$::env(PDN_RAIL_LAYER) $::env(PDN_VERTICAL_LAYER)"

# Bar centres in um. Each sits midway between two cell rows (row origin 3.78,
# row height 3.78), so it stays clear of the via stacks on the rails.
set ::tt_bars(VPWR) {51.03 674.73}
set ::tt_bars(VGND) {54.81 678.51}
set ::tt_bar_width 2.0
set ::tt_link_width 1.0
set ::tt_min_pin_height 690.0

proc tt_um {v} {
    return [expr {int(round($v * [[ord::get_db_block] getDbUnitsPerMicron]))}]
}

# Array of single-cut Via3 centred on (x, y), inside a width x height overlap.
proc tt_via3 {swire x y width height} {
    set via [[ord::get_db_tech] findVia Via3_XY]
    if { $via == "NULL" } {
        utl::error PDN 9001 "Via3_XY not found in the technology LEF"
    }
    set pitch [tt_um 0.48]
    set cols [expr {int(($width - [tt_um 0.2]) / $pitch) + 1}]
    set rows [expr {int(($height - [tt_um 0.29]) / $pitch) + 1}]
    for {set i 0} {$i < $cols} {incr i} {
        for {set j 0} {$j < $rows} {incr j} {
            set vx [expr {$x + (2 * $i - $cols + 1) * $pitch / 2}]
            set vy [expr {$y + (2 * $j - $rows + 1) * $pitch / 2}]
            odb::dbSBox_create $swire $via $vx $vy STRIPE
        }
    }
}

proc tt_macro_power {} {
    set block [ord::get_db_block]
    set tech [ord::get_db_tech]
    set m3 [$tech findLayer Metal3]
    set m4 [$tech findLayer Metal4]

    set macro NULL
    foreach inst [$block getInsts] {
        if { [[$inst getMaster] getName] == "eFPGA" } { set macro $inst }
    }
    if { $macro == "NULL" } {
        utl::error PDN 9002 "eFPGA macro instance not found"
    }
    set ox [[$macro getBBox] xMin]
    set oy [[$macro getBBox] yMin]

    set bar_w [tt_um $::tt_bar_width]
    set link_w [tt_um $::tt_link_width]

    foreach name {VPWR VGND} {
        set net [$block findNet $name]

        # Full-height stripes drawn by pdngen
        set stripes {}
        foreach sw [$net getSWires] {
            foreach box [$sw getWires] {
                if { [$box isVia] } { continue }
                if { [[$box getTechLayer] getName] != "Metal4" } { continue }
                if { [$box yMax] - [$box yMin] < [tt_um $::tt_min_pin_height] } { continue }
                lappend stripes [list [$box xMin] [$box yMin] [$box xMax] [$box yMax]]
            }
        }
        if { [llength $stripes] < 2 } {
            utl::error PDN 9003 "$name: expected full-height stripes on both sides of the macro"
        }

        # Supply columns of the macro, as x range -> y range
        array unset cols
        foreach mpin [[[$macro getMaster] findMTerm $name] getMPins] {
            foreach geom [$mpin getGeometry] {
                if { [[$geom getTechLayer] getName] != "Metal4" } { continue }
                set key "[$geom xMin] [$geom xMax]"
                set lo [$geom yMin]
                set hi [$geom yMax]
                if { [info exists cols($key)] } {
                    lassign $cols($key) old_lo old_hi
                    set lo [expr {min($lo, $old_lo)}]
                    set hi [expr {max($hi, $old_hi)}]
                }
                set cols($key) [list $lo $hi]
            }
        }

        set swire [odb::dbSWire_create $net ROUTED]
        lassign $::tt_bars($name) bottom top
        set bottom [tt_um $bottom]
        set top [tt_um $top]

        # Metal3 bars across the tile, tied to the full-height stripes
        set left [tcl::mathfunc::min {*}[lmap s $stripes {lindex $s 0}]]
        set right [tcl::mathfunc::max {*}[lmap s $stripes {lindex $s 2}]]
        foreach y [list $bottom $top] {
            odb::dbSBox_create $swire $m3 $left [expr {$y - $bar_w / 2}] \
                $right [expr {$y + $bar_w / 2}] STRIPE
            foreach s $stripes {
                lassign $s x0 y0 x1 y1
                tt_via3 $swire [expr {($x0 + $x1) / 2}] $y [expr {$x1 - $x0}] $bar_w
            }
        }

        # Metal4 links from each macro column to both bars, overlapping the pin
        set overlap [tt_um 1.0]
        foreach key [array names cols] {
            lassign $key x0 x1
            lassign $cols($key) lo hi
            set x [expr {$ox + ($x0 + $x1) / 2}]
            set xl [expr {$x - $link_w / 2}]
            set xr [expr {$x + $link_w / 2}]
            odb::dbSBox_create $swire $m4 $xl [expr {$bottom - $bar_w / 2}] \
                $xr [expr {$oy + $lo + $overlap}] STRIPE
            odb::dbSBox_create $swire $m4 $xl [expr {$oy + $hi - $overlap}] \
                $xr [expr {$top + $bar_w / 2}] STRIPE
            foreach y [list $bottom $top] {
                tt_via3 $swire $x $y $link_w $bar_w
            }
        }

        # Tile power pins
        set bterm [$block findBTerm $name]
        if { $bterm == "NULL" } {
            set bterm [odb::dbBTerm_create $net $name]
        }
        $bterm setSigType [$net getSigType]
        $bterm setIoType INOUT
        $bterm setSpecial
        set bpin [odb::dbBPin_create $bterm]
        $bpin setPlacementStatus FIRM
        foreach s $stripes {
            lassign $s x0 y0 x1 y1
            odb::dbBox_create $bpin $m4 $x0 $y0 $x1 $y1
        }

        puts "\[INFO\] $name: [array size cols] macro columns, [llength $stripes] tile power stripes"
    }
}

# Run tt_macro_power right after LibreLane's pdngen call.
rename pdngen tt_pdngen
proc pdngen {args} {
    uplevel 1 [list tt_pdngen {*}$args]
    tt_macro_power
}
