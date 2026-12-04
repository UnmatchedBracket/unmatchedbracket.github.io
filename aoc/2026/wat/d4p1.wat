(module
    (import "console" "log" (func $log (param i32)))
    (import "console" "log" (func $log2 (param i32 i32)))
    (import "console" "log" (func $log3 (param i32 i32 i32)))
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

    (func $scratchptr (param $i i32) (result i32)
        i32.const 0x6000
        local.get $i
        i32.add
    )

    (func $getbarcode (param $row i32) (param $i i32) (result i32)
        i32.const 0x8001
        local.get $row
        i32.const 0x20
        i32.mul
        local.get $i
        i32.add
        i32.add
        i32.load8_u
    )

    (func $getcolori (param $c i32) (result i32)
        ;; i'm too lazy to do a lut so have cursed math instead
        local.get $c
        local.get $c
        i32.mul
        i32.const 2128
        i32.rem_u
        i32.const 1224
        i32.rem_u
        i32.const 229
        i32.div_u
    )

    (global $groupcount (mut i32) (i32.const 0))
    (func $loaddata
        (local $workp i32)
        (local $linestart i32)
        (local $temp i32)
        i32.const -1
        global.set $p
        i32.const 0x8000
        local.tee $linestart
        i32.const 1
        i32.add
        local.set $workp
        (loop $readloop
            call $read
            local.tee $temp
            (block $guh (param i32)
                i32.const 63 ;; '?'
                i32.ne
                br_if $guh
                local.get $workp
                i32.const 0
                i32.store8
                local.get $workp
                i32.const 1
                i32.add
                local.set $workp
                br $readloop
            )
            (block $color
                local.get $temp
                i32.const 0x20 ;; if it's above space and not covered yet it's probably a color
                i32.lt_u
                br_if $color
                local.get $workp
                local.get $temp
                call $getcolori
                i32.const 1
                i32.add
                i32.store8
                local.get $workp
                i32.const 1
                i32.add
                local.set $workp
                br $readloop
            )
            (block $nl
                local.get $temp
                i32.const 10 ;; '\n'
                i32.ne
                br_if $nl
                ;; write line len
                local.get $linestart
                local.get $workp
                local.get $linestart
                i32.sub
                i32.const 1
                i32.sub
                i32.store8
                ;; up group count
                global.get $groupcount
                i32.const 1
                i32.add
                global.set $groupcount
                ;; then go to next line
                local.get $linestart
                i32.const 0x20
                i32.add
                local.tee $linestart
                i32.const 1
                i32.add
                local.set $workp
                br $readloop
            )
            ;; assume null, end loop
        )
    )

    (func $best4group (param $g i32) (result i32)
        (local $groupsize i32)
        (local $instcount i32)
        (local $i i32)
        (local $bar_value i32)
        (local $pattern_ptr i32)
        (local $pattern_value i32)
        local.get $g
        i32.const -1
        call $getbarcode
        local.set $groupsize
        ;; local.get $g
        ;; call $log
        ;; local.get $groupsize
        ;; call $log
        (loop $tillyoumakeit
            local.get $instcount
            i32.const 1
            i32.add
            local.set $instcount
            i32.const 0
            local.set $i
            (loop $prepare
                local.get $i
                call $scratchptr
                i32.const 0
                i32.store8
                ;; loop inc and check
                local.get $i
                i32.const 1
                i32.add
                local.tee $i
                local.get $instcount
                i32.le_u
                br_if $prepare
            )
            i32.const 0
            local.set $i
            (loop $doesitwork
                (block $checks
                    local.get $g
                    local.get $i
                    call $getbarcode
                    local.tee $bar_value
                    ;; all is good immediately if the barcode is ? here
                    i32.eqz
                    br_if $checks
                    ;; ok now we care what the pattern has
                    local.get $i
                    local.get $instcount
                    i32.rem_u
                    call $scratchptr
                    local.tee $pattern_ptr
                    i32.load8_u
                    local.tee $pattern_value
                    ;; if it's zero write it
                    (block $write (param i32)
                        local.get $pattern_value
                        br_if $write
                        local.get $pattern_ptr
                        local.get $bar_value
                        i32.store8
                        ;; and we good
                        br $checks
                    )
                    ;; else if it mismatches we're joever
                    local.get $pattern_value
                    local.get $bar_value
                    i32.ne
                    br_if $tillyoumakeit
                )
                ;; loop inc and check
                local.get $i
                i32.const 1
                i32.add
                local.tee $i
                local.get $groupsize
                i32.lt_u
                br_if $doesitwork
            )
            local.get $instcount
            call $log
            local.get $instcount
            return
        )
        ;; you shouldn't be here
        i32.const 1000000
    )

    (func (export "run") (result i32)
        (local $groupi i32)
        (local $total i32)
        call $loaddata

        (loop $groups
            local.get $groupi
            call $best4group
            local.get $total
            i32.add
            local.set $total
            ;; loop inc and check
            local.get $groupi
            i32.const 1
            i32.add
            local.tee $groupi
            global.get $groupcount
            i32.lt_u
            br_if $groups
        )
        
        local.get $total
    )
)