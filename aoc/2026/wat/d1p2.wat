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

    (func $getptr (param $n i32) (result i32)
        i32.const 0x4000
        local.get $n
        i32.const 2
        i32.mul
        i32.add
    )

    (global $maxnum (mut i32) (i32.const 0))
    (func (export "run") (result i32)
        (local $memp i32)
        (local $temp i32)
        i32.const -1
        global.set $p
        (block $readloop
            (loop $readloopi
                ;; break out if that's it
                call $peek
                i32.const 0x20
                i32.lt_u
                br_if $readloop
                ;; read number and increment matching group
                call $readnum
                local.tee $temp
                (block $ismax (param i32)
                    global.get $maxnum
                    i32.lt_u
                    br_if $ismax
                    local.get $temp
                    global.set $maxnum
                )
                local.get $temp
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
        global.get $maxnum
        call $log

        call $smallestgroup
        call $smallestgroup
        call $smallestgroup
        i32.mul
        i32.mul
    )

    (func $smallestgroup (result i32)
        (local $i i32)
        (local $mini i32)
        (local $minv i32)
        (local $temp i32)
        i32.const 1
        local.set $i
        i32.const 0xffffffff
        local.set $minv
        (loop $loop
            local.get $i
            call $getptr
            i32.load16_u
            local.tee $temp
            (block $lt (param i32)
                local.get $minv
                i32.ge_u
                br_if $lt
                ;; also make sure it isn't 0
                local.get $temp
                i32.eqz
                br_if $lt
                ;; biggest woo
                local.get $i
                local.set $mini
                local.get $temp
                local.set $minv
            )

            local.get $i
            i32.const 1
            i32.add
            local.tee $i
            global.get $maxnum
            i32.lt_u
            br_if $loop
        )
        ;; clear so we don't get the same thing next time
        local.get $mini
        call $getptr
        i32.const 0
        i32.store16
        ;; ok now have index
        local.get $mini
        call $log
        local.get $mini
    )
)