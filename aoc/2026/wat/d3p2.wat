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

    (func $gettree (param $x i32) (param $y i32) (result i32)
        i32.const 0x8000
        local.get $y
        i32.const 0x100
        i32.mul
        local.get $x
        i32.add
        i32.add
        i32.load8_u
    )

    (global $gridsize (mut i32) (i32.const 0))
    (func $loaddata
        (local $workp i32)
        (local $linestart i32)
        (local $temp i32)
        i32.const -1
        global.set $p
        i32.const 0x8000
        local.tee $workp
        local.set $linestart
        (loop $readloop
            call $read
            local.tee $temp
            (block $tree (param i32)
                i32.const 35 ;; '#'
                i32.ne
                br_if $tree
                local.get $workp
                i32.const 1
                i32.store8
                local.get $workp
                i32.const 1
                i32.add
                local.set $workp
                br $readloop
            )
            (block $dot
                local.get $temp
                i32.const 46 ;; '.'
                i32.ne
                br_if $dot
                local.get $workp
                i32.const 0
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
                ;; log line len
                local.get $workp
                local.get $linestart
                i32.sub
                global.set $gridsize
                ;; then go to next line
                local.get $linestart
                i32.const 0x100
                i32.add
                local.tee $linestart
                local.set $workp
                br $readloop
            )
            ;; assume null, end loop
        )
    )

    (func $max (param $a i32) (param $b i32) (result i32)
        (block $lt
            local.get $a
            local.get $b
            i32.lt_u
            br_if $lt
            local.get $a
            return
        )
        local.get $b
    )

    (func (export "run") (result i32)
        (local $maxsize i32)
        (local $x i32)
        (local $y i32)
        (local $size i32)
        (local $rot i32)
        (local $hits i32)
        call $loaddata

        (loop $loop_x
            ;; for progress bar-ish
            local.get $x
            call $log

            i32.const 0
            local.set $y
            (loop $loop_y
                ;; no validity check for p2 - rotated squares makes that useless
                i32.const 1
                local.set $size

                global.get $gridsize
                local.get $x
                local.get $y
                call $max
                i32.sub
                local.set $maxsize

                (loop $loop_size
                    i32.const 0
                    local.set $rot
                    (loop $loop_rot
                        (block $magic
                            ;; this is where the magic happens bois
                            local.get $x
                                local.get $rot
                                i32.add
                            local.get $y
                            call $gettree
                            i32.eqz
                            br_if $magic
                            local.get $x
                            local.get $y
                                local.get $size
                                i32.add
                                    local.get $rot
                                    i32.sub
                            call $gettree
                            i32.eqz
                            br_if $magic
                            local.get $x
                                local.get $size
                                i32.add
                            local.get $y
                                    local.get $rot
                                    i32.add
                            call $gettree
                            i32.eqz
                            br_if $magic
                            local.get $x
                                local.get $size
                                i32.add
                                    local.get $rot
                                    i32.sub
                            local.get $y
                                local.get $size
                                i32.add
                            call $gettree
                            i32.eqz
                            br_if $magic
                            ;; we got a square bois
                            local.get $hits
                            i32.const 1
                            i32.add
                            local.set $hits
                            ;; log ts
                            ;; local.get $x
                            ;; local.get $y
                            ;; local.get $size
                            ;; call $log3
                        ) ;; $magic
                        ;; loop inc and check
                        local.get $rot
                        i32.const 1
                        i32.add
                        local.tee $rot
                        local.get $size
                        i32.lt_u
                        br_if $loop_rot
                    )
                    ;; loop inc and check
                    local.get $size
                    i32.const 1
                    i32.add
                    local.tee $size
                    local.get $maxsize
                    i32.lt_u
                    br_if $loop_size
                )
                ;; loop inc and check
                local.get $y
                i32.const 1
                i32.add
                local.tee $y
                global.get $gridsize
                ;; i32.const 1
                ;; i32.sub
                i32.lt_u
                br_if $loop_y
            )
            ;; loop inc and check
            local.get $x
            i32.const 1
            i32.add
            local.tee $x
            global.get $gridsize
            ;; i32.const 1
            ;; i32.sub
            i32.lt_u
            br_if $loop_x
        )

        local.get $hits
    )
)