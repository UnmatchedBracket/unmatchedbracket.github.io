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

    (func $getptr (param $n i32) (result i32)
        i32.const 0x4000
        local.get $n
        i32.const 2
        i32.mul
        i32.add
    )

    (global $pos (mut i32) (i32.const 0))

    (func $schmoove (param $n i32)
        (local $ptr i32)
        (local $temp i32)
        local.get $n
        call $getptr
        local.tee $ptr
        i32.load16_u
        call $log
        (loop $move
            (block $groove
                local.get $ptr
                i32.load16_u
                local.tee $temp
                i32.eqz
                br_if $groove
                local.get $ptr
                local.get $temp
                i32.const 1
                i32.sub
                i32.store16
                (loop $uppies
                    global.get $pos
                    i32.const 1
                    i32.add
                    global.set $pos
                    global.get $pos
                    i32.const 6
                    i32.rem_u
                    local.get $n
                    i32.ne
                    br_if $uppies
                )
                br $move
            )
        )
    )

    (func (export "run") (result i32)
        (local $pos i32)
        (local $temp i32)
        (local $i i32)
        i32.const -1
        global.set $p

        (block $readloop
            (loop $readloopi
                ;; break out if that's it
                call $read
                local.tee $temp
                i32.const 0x20
                i32.lt_u
                br_if $readloop
                ;; this time just store the values for now
                local.get $temp
                call $getcolori
                call $getptr
                local.tee $temp
                local.get $temp
                i32.load16_u
                i32.const 1
                i32.add
                i32.store16
                br $readloopi
            )
        )
        
        i32.const 0
        call $schmoove
        i32.const 5
        call $schmoove
        i32.const 4
        call $schmoove
        i32.const 3
        call $schmoove
        i32.const 2
        call $schmoove
        i32.const 1
        call $schmoove

        global.get $pos
    )
)