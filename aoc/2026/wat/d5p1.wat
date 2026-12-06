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

    ;; (func $getbutton (param $row i32) (param $i i32) (result i32)
    ;;     i32.const 0x8001
    ;;     local.get $row
    ;;     i32.const 0x20
    ;;     i32.mul
    ;;     local.get $i
    ;;     i32.add
    ;;     i32.add
    ;;     i32.load8_u
    ;; )

    ;; type ids:
    ;;  - 0: append A
    ;;  - 1: multiply by A
    ;;  - 2: divide by A
    ;;  - 3: sub A with B
    ;;  - 4: octal
    ;;  - 5: bksp, aka [/10]

    (global $buttoncount (mut i32) (i32.const 0))
    (func $loaddata
        (local $workp i32)
        (local $temp i32)
        (local $digit1 i32)
        i32.const -1
        global.set $p
        i32.const 0x100
        local.set $workp
        (loop $readloop
            call $read
            (block $isbutton (param i32)
                i32.const 91 ;; '['
                i32.ne
                br_if $isbutton
                (block $cases
                    call $read
                    local.tee $temp
                    (block $bksp (param i32)
                        i32.const 98 ;; 'b'
                        i32.ne
                        br_if $bksp
                        ;; nom nom nom
                        global.get $p
                        i32.const 4
                        i32.add
                        global.set $p
                        ;; write id=5
                        local.get $workp
                        i32.const 5
                        i32.store8
                        ;; we cool :D
                        br $cases
                    )
                    (block $oct
                        local.get $temp
                        i32.const 111 ;; 'o'
                        i32.ne
                        br_if $oct
                        ;; nom nom nom
                        global.get $p
                        i32.const 3
                        i32.add
                        global.set $p
                        ;; write id=4
                        local.get $workp
                        i32.const 4
                        i32.store8
                        ;; we cool :D
                        br $cases
                    )
                    (block $mul
                        local.get $temp
                        i32.const 42 ;; '*'
                        i32.ne
                        br_if $mul
                        ;; get the digit
                        call $read
                        i32.const 0x30
                        i32.sub
                        local.set $temp
                        ;; eat the ]
                        call $read
                        drop
                        ;; write id=1
                        local.get $workp
                        i32.const 1
                        i32.store8
                        ;; write digit
                        local.get $workp
                        i32.const 1
                        i32.add
                        local.get $temp
                        i32.store8
                        ;; we cool :D
                        br $cases
                    )
                    (block $div
                        local.get $temp
                        i32.const 47 ;; '/'
                        i32.ne
                        br_if $div
                        ;; get the digit
                        call $read
                        i32.const 0x30
                        i32.sub
                        local.set $temp
                        ;; eat the ]
                        call $read
                        drop
                        ;; write id=2
                        local.get $workp
                        i32.const 2
                        i32.store8
                        ;; write digit
                        local.get $workp
                        i32.const 1
                        i32.add
                        local.get $temp
                        i32.store8
                        ;; we cool :D
                        br $cases
                    )
                    ;; assume digit
                    local.get $temp
                    i32.const 0x30
                    i32.sub
                    local.set $digit1
                    call $read
                    local.tee $temp
                    (block $subs (param i32)
                        i32.const 45 ;; '-'
                        i32.ne
                        br_if $subs
                        ;; eat the >
                        call $read
                        drop
                        ;; then get the second part
                        call $read
                        i32.const 0x30
                        i32.sub
                        local.set $temp
                        ;; eat the ]
                        call $read
                        drop
                        ;; write id=3
                        local.get $workp
                        i32.const 3
                        i32.store8
                        ;; write first digit
                        local.get $workp
                        i32.const 1
                        i32.add
                        local.get $digit1
                        i32.store8
                        ;; write second digit
                        local.get $workp
                        i32.const 2
                        i32.add
                        local.get $temp
                        i32.store8
                        ;; we cool :D
                        br $cases
                    )
                    ;; lone digit!
                    ;; write id=0
                    local.get $workp
                    i32.const 0
                    i32.store8
                    ;; write digit
                    local.get $workp
                    i32.const 1
                    i32.add
                    local.get $digit1
                    i32.store8
                )
                local.get $workp
                i32.const 3
                i32.add
                local.set $workp
                global.get $buttoncount
                i32.const 1
                i32.add
                global.set $buttoncount
                ;; read pointer should be on the space, not helpful
                ;; get to the next [
                call $read
                drop
                br $readloop
            )
            ;; assume null, end loop
        )
        ;; for convenience, write a do-nothing button
        ;; write id=1
        local.get $workp
        i32.const 1
        i32.store8
        ;; write digit
        local.get $workp
        i32.const 1
        i32.add
        i32.const 1
        i32.store8
    )

    (func $applybutton (param $cooktime i32) (param $button i32) (result i32)
        (local $memp i32)
        (local $temp i32)
        (local $temp2 i32)
        (local $temp3 i32)
        (local $digit1 i32)
        (local $digit2 i32)
        i32.const 0x100
        local.get $button
        i32.const 3
        i32.mul
        i32.add
        local.tee $memp
        i32.load8_u
        local.tee $temp
        (block $append (param i32) ;; id 0
            br_if $append
            local.get $cooktime
            i32.const 10
            i32.mul
            
            local.get $memp
            i32.const 1
            i32.add
            i32.load8_u
            
            i32.add
            return
        )
        (block $mul ;; id 1
            local.get $temp
            i32.const 1
            i32.ne
            br_if $mul
            
            local.get $memp
            i32.const 1
            i32.add
            i32.load8_u
            
            local.get $cooktime
            i32.mul
            return
        )
        (block $div ;; id 2
            local.get $temp
            i32.const 2
            i32.ne
            br_if $div
            
            local.get $cooktime

            local.get $memp
            i32.const 1
            i32.add
            i32.load8_u
            
            i32.div_u
            return
        )
        (block $subs ;; id 3
            local.get $temp
            i32.const 3
            i32.ne
            br_if $subs
            ;; temp is the result
            i32.const 0
            local.set $temp
            ;; temp2 is the multiplier
            i32.const 1
            local.set $temp2
            ;; load the digits
            local.get $memp
            i32.const 1
            i32.add
            i32.load8_u
            local.set $digit1
            local.get $memp
            i32.const 2
            i32.add
            i32.load8_u
            local.set $digit2

            (loop $itssubbintime
                local.get $cooktime
                i32.const 10
                i32.rem_u
                local.tee $temp3
                (block $shouldisub (param i32)
                    local.get $digit1
                    i32.ne
                    br_if $shouldisub
                    local.get $digit2
                    local.set $temp3
                )
                local.get $temp3
                local.get $temp2
                i32.mul
                local.get $temp
                i32.add
                local.set $temp

                local.get $temp2
                i32.const 10
                i32.mul
                local.set $temp2

                local.get $cooktime
                i32.const 10
                i32.div_u
                local.tee $cooktime
                br_if $itssubbintime
            )
            local.get $temp
            return
        )
        (block $oct ;; id 4
            local.get $temp
            i32.const 4
            i32.ne
            br_if $oct
            ;; temp is the result
            i32.const 0
            local.set $temp
            ;; temp2 is the multiplier
            i32.const 1
            local.set $temp2
            (loop $octify
                local.get $cooktime
                i32.const 8
                i32.rem_u
                local.get $temp2
                i32.mul
                local.get $temp
                i32.add
                local.set $temp

                local.get $temp2
                i32.const 10
                i32.mul
                local.set $temp2

                local.get $cooktime
                i32.const 8
                i32.div_u
                local.tee $cooktime
                br_if $octify
            )
            local.get $temp
            return
        )
        (block $bksp ;; id 5
            local.get $temp
            i32.const 5
            i32.ne
            br_if $bksp
            local.get $cooktime
            i32.const 10
            i32.div_u
            return
        )
        i32.const -10000
    )

    (global $numcount (mut i32) (i32.const 0))
    (func $ifitsnew (param $n i32) (result i32)
        (local $i i32)
        (loop $loop
            (block $break
                local.get $i
                global.get $numcount
                i32.ge_u
                br_if $break

                i32.const 0x200
                local.get $i
                i32.const 4
                i32.mul
                i32.add
                i32.load
                (block $same (param i32)
                    local.get $n
                    i32.ne
                    br_if $same
                    i32.const 0
                    return
                )
                local.get $i
                i32.const 1
                i32.add
                local.set $i
                br $loop
            )
        )
        ;; not a dupe
        i32.const 0x200
        local.get $i
        i32.const 4
        i32.mul
        i32.add
        local.get $n
        i32.store

        global.get $numcount
        i32.const 1
        i32.add
        global.set $numcount

        local.get $n
    )

    (func (export "run") (result i32)
        (local $btnA i32)
        (local $btnB i32)
        (local $btnC i32)
        (local $total i32)
        call $loaddata

        (loop $a
            i32.const 0
            local.set $btnB
            (loop $b
                i32.const 0
                local.set $btnC
                (loop $c
                    i32.const 0
                    local.get $btnA
                    call $applybutton
                    local.get $btnB
                    call $applybutton
                    local.get $btnC
                    call $applybutton

                    call $ifitsnew
                    local.get $total
                    i32.add
                    local.set $total
                    ;; loop inc and check
                    local.get $btnC
                    i32.const 1
                    i32.add
                    local.tee $btnC
                    global.get $buttoncount
                    i32.le_u
                    br_if $c
                )
                ;; loop inc and check
                local.get $btnB
                i32.const 1
                i32.add
                local.tee $btnB
                global.get $buttoncount
                i32.le_u
                br_if $b
            )
            ;; loop inc and check
            local.get $btnA
            i32.const 1
            i32.add
            local.tee $btnA
            global.get $buttoncount
            i32.le_u
            br_if $a
        )

        local.get $total
    )
)