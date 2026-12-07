(module
    (import "console" "log" (func $log (param i32)))
    (import "console" "log" (func $log2 (param i32 i32)))
    (import "console" "log" (func $log3 (param i32 i32 i32)))
    (import "console" "log" (func $log4 (param i32 i32 i32 i32)))
    (memory (export "inputmem") 16)
    (global $p (mut i32) (i32.const 0))
    (func $read (result i32)
        global.get $p
        i32.const 1
        i32.add
        global.set $p
        global.get $p
        i32.load8_u
    )
    (func $peek (result i32)
        global.get $p
        i32.const 1
        i32.add
        i32.load8_u
    )
    (func $peekprev (result i32)
        global.get $p
        i32.load8_u
    )
    (func $readnum (result i32)
        (local $num i32)
        (local $temp i32)
        (loop $readloop
            (block $q
                call $read
                local.tee $temp
                i32.const 0x30
                i32.lt_u
                br_if $q
                local.get $temp
                i32.const 0x30
                i32.sub
                local.get $num
                i32.const 10
                i32.mul
                i32.add
                local.set $num
                br $readloop
            )
        )
        local.get $num
    )

    (func $node_ptr (param $n i32) (result i32)
        i32.const 0x8000
        local.get $n
        i32.const 9
        i32.mul
        i32.add
    )

    (func $node_getdegree (param $n i32) (result i32)
        local.get $n
        call $node_ptr
        i32.load8_u
    )

    (func $node_getconn (param $n i32) (param $c i32) (result i32)
        local.get $n
        call $node_ptr
        i32.const 1
        i32.add
        local.get $c
        i32.const 2
        i32.mul
        i32.add
        i32.load16_u
    )

    (func $node_addconn (param $n i32) (param $new i32)
        local.get $n
        call $node_ptr
        local.get $n
        call $node_getdegree
        i32.const 2
        i32.mul
        i32.const 1
        i32.add
        i32.add
        local.get $new
        i32.store16

        (block $newnode
            local.get $n
            call $node_getdegree
            br_if $newnode
            global.get $nodecount
            i32.const 1
            i32.add
            global.set $nodecount
        )

        local.get $n
        call $node_ptr
        local.get $n
        call $node_getdegree
        i32.const 1
        i32.add
        i32.store8
    )

    (global $nodecount (mut i32) (i32.const 0))
    (func $loaddata
        (local $workp i32)
        (local $nodenum i32)
        (local $temp i32)
        i32.const -1
        global.set $p
        i32.const 0x8000
        local.set $workp
        (loop $readloop
            (block $q
                call $readnum
                local.tee $nodenum
                i32.eqz
                br_if $q

                (loop $subloop
                    call $readnum
                    local.tee $temp
                    local.get $nodenum
                    call $node_addconn
                    local.get $nodenum
                    local.get $temp
                    call $node_addconn

                    call $peekprev
                    i32.const 10 ;; newline
                    i32.ne
                    br_if $subloop
                )
                br $readloop
            )
        )
    )

    (func $sharedneighbor (param $na i32) (param $nb i32) (param $not i32) (result i32)
        (local $ai i32)
        (local $bi i32)
        (local $adeg i32)
        (local $bdeg i32)
        (local $temp i32)
        local.get $na
        call $node_getdegree
        local.set $adeg
        local.get $nb
        call $node_getdegree
        local.set $bdeg
        (loop $aloop
            i32.const 0
            local.set $bi
            (loop $bloop
                local.get $na
                local.get $ai
                call $node_getconn
                local.get $nb
                local.get $bi
                call $node_getconn
                local.tee $temp
                i32.ne
                (block $match (param i32)
                    br_if $match
                    local.get $temp
                    local.get $not
                    i32.eq
                    br_if $match
                    local.get $temp
                    return
                )
                ;; loop inc and check
                local.get $bi
                i32.const 1
                i32.add
                local.tee $bi
                local.get $bdeg
                i32.lt_u
                br_if $bloop
            )
            ;; loop inc and check
            local.get $ai
            i32.const 1
            i32.add
            local.tee $ai
            local.get $adeg
            i32.lt_u
            br_if $aloop
        )
        i32.const 0
    )

    (func $theotherneighbor (param $node i32) (param $not1 i32) (param $not2 i32) (param $not3 i32) (result i32)
        (local $i i32)
        (local $deg i32)
        (local $temp i32)
        local.get $node
        call $node_getdegree
        local.set $deg
        (loop $loop
            local.get $node
            local.get $i
            call $node_getconn
            local.tee $temp
            (block $match (param i32)
                local.get $not1
                i32.eq
                br_if $match

                local.get $temp
                local.get $not2
                i32.eq
                br_if $match

                local.get $temp
                local.get $not3
                i32.eq
                br_if $match

                local.get $temp
                return
            )
            ;; loop inc and check
            local.get $i
            i32.const 1
            i32.add
            local.tee $i
            local.get $deg
            i32.lt_u
            br_if $loop
        )
        i32.const 0
    )

    (func $subfindthing (param $na i32) (param $nb i32) (param $nc i32) (param $nd i32) (param $target i32) (result i32)
        (local $i i32)
        ;; phase B - into the middle
        ;; #a##
        ;; #bc#
        ;; #d##
        (loop $loop
            (block $check
                local.get $nb
                local.get $target
                i32.ne
                br_if $check
                local.get $i
                return 
            )
            ;; (1) set a to a and c's neighbor (not b)
            ;; ##a#
            ;; #bc#
            ;; #d##
            local.get $na
            local.get $nc
            local.get $nb
            call $sharedneighbor
            local.set $na
            ;; (2) set d to d and c's neighbor (not b)
            ;; ##a#
            ;; #bc#
            ;; ##d#
            local.get $nd
            local.get $nc
            local.get $nb
            call $sharedneighbor
            local.set $nd
            ;; (3) save c for later shifting
            local.get $nc
            ;; (4) set c to the only other neighbor
            ;; ##a#
            ;; #b#c
            ;; ##d#
            local.get $nc
            local.get $na
            local.get $nb
            local.get $nd
            call $theotherneighbor
            local.set $nc
            ;; (5) shift b to where c was
            ;; ##a#
            ;; ##bc
            ;; ##d#
            local.set $nb
            ;; loop inc and don't fall off
            local.get $i
            i32.const 1
            i32.add
            local.set $i
            local.get $nb
            br_if $loop
        )
        i32.const -1
    )

    (func $findthing (param $corner i32) (param $side1 i32) (param $target i32) (result i32 i32)
        (local $i i32)
        (local $na i32)
        (local $nb i32)
        (local $nc i32)
        (local $nd i32)
        (local $temp i32)

        local.get $corner
        local.tee $nb
        local.get $side1
        i32.const 0
        i32.const 0
        call $theotherneighbor
        local.set $nc
        local.get $side1
        local.set $nd
        
        ;; phase A - walk the side
        ;; a##
        ;; bc#
        ;; d##
        (loop $loop
            (block $letssee
                local.get $na
                local.get $nb
                local.get $nc
                local.get $nd
                local.get $target
                call $subfindthing
                local.tee $temp
                i32.const -1
                i32.eq
                br_if $letssee
                local.get $i
                local.get $temp
                return
            )
            ;; (1) set c to c and d's neighbor (not b)
            ;; a##
            ;; b##
            ;; dc#
            ;; ###
            local.get $nc
            local.get $nd
            local.get $nb
            call $sharedneighbor
            local.set $nc
            ;; (2) save b and d for later shifting
            local.get $nb
            local.get $nd
            ;; (3) set d to the neighbor that isn't c or b
            ;; a##
            ;; b##
            ;; #c#
            ;; d##
            local.get $nd
            local.get $nc
            local.get $nb
            i32.const 0
            call $theotherneighbor
            local.set $nd
            ;; (4) finish the shift
            ;; ###
            ;; a##
            ;; bc#
            ;; d##
            local.set $nb
            local.set $na
            ;; loop inc and don't fall off
            local.get $i
            i32.const 1
            i32.add
            local.set $i
            local.get $nb
            br_if $loop
        )
        i32.const -1
        i32.const -1
    )

    (func $trythis (param $corner i32) (param $side i32) (result i32 i32)
        (local $x1 i32)
        (local $y1 i32)
        (local $x2 i32)
        (local $y2 i32)
        (local $x3 i32)
        (local $y3 i32)
        (local $x2026 i32)
        (local $y2026 i32)

        local.get $corner
        local.get $side
        i32.const 1
        call $findthing
        local.set $x1
        local.set $y1

        local.get $corner
        local.get $side
        i32.const 2
        call $findthing
        local.set $x2
        local.set $y2

        local.get $corner
        local.get $side
        i32.const 3
        call $findthing
        local.set $x3
        local.set $y3

        (block $evil
            local.get $x1
            local.get $x3
            i32.gt_u
            br_if $evil
            
            local.get $x2
            local.get $x1
            i32.gt_u
            br_if $evil
            
            local.get $y1
            local.get $y2
            i32.gt_u
            br_if $evil

            ;; we got it bois
            ;; find 2026
            local.get $corner
            local.get $side
            i32.const 2026
            call $findthing
            local.set $x2026
            local.set $y2026
            ;; and shift it
            local.get $x2026
            local.get $x1
            i32.sub
            i32.const 47
            i32.add

            local.get $y2026
            local.get $y1
            i32.sub
            i32.const 30
            i32.add
            return
        )
        i32.const -1
        i32.const -1
    )

    (func (export "run") (result i32 i32)
        (local $needsteps i32)
        (local $i i32)
        (local $side i32)
        (local $temp1 i32)
        (local $temp2 i32)
        call $loaddata

        global.get $nodecount
        f32.convert_i32_u
        f32.sqrt
        i32.trunc_f32_u
        i32.const 2
        i32.div_u
        local.set $needsteps

        (loop $findcorner
            local.get $i
            i32.const 1
            i32.add
            local.tee $i
            call $node_getdegree
            i32.const 2
            i32.ne
            (block $hmmm (param i32)
                br_if $hmmm
                ;; try both ways
                ;; way 1
                local.get $i
                local.get $i
                i32.const 0
                call $node_getconn
                call $trythis
                local.set $temp2
                local.set $temp1
                (block $yipee
                    local.get $temp1
                    i32.const -1
                    i32.eq
                    br_if $yipee
                    local.get $temp1
                    local.get $temp2
                    return
                )
                ;; way 2
                local.get $i
                local.get $i
                i32.const 1
                call $node_getconn
                call $trythis
                local.set $temp2
                local.set $temp1
                (block $yipee
                    local.get $temp1
                    i32.const -1
                    i32.eq
                    br_if $yipee
                    local.get $temp1
                    local.get $temp2
                    return
                )
            )
            br $findcorner
        )
        i32.const -1
        i32.const -1
    )
)