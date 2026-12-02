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

    (func (export "run") (result i32)
        (local $pos i32)
        (local $temp i32)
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
                ;; up the pos, then up it more until modulo works
                local.get $temp
                call $getcolori
                local.set $temp
                (loop $uppies
                    local.get $pos
                    i32.const 1
                    i32.add
                    local.tee $pos
                    i32.const 6
                    i32.rem_u
                    local.get $temp
                    i32.ne
                    br_if $uppies
                )
                br $readloopi
            )
        )
        local.get $pos
    )
)