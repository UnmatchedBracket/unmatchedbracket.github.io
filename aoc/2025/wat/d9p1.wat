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

    ;; mem format:
    ;; XXXXYYYYZZZZGG

    (func $iabs (param $x i32) (result i32)
        local.get $x
        (block $neg (param i32) (result i32)
            local.get $x
            i32.const 0
            i32.ge_s
            br_if $neg
            i32.const -1
            i32.mul
        )
    )

    (func $nodeareas (param $a i32) (param $b i32) (result i64)
        (local $ptra i32)
        (local $ptrb i32)
        local.get $a
        i32.const 8
        i32.mul
        local.set $ptra
        local.get $b
        i32.const 8
        i32.mul
        local.set $ptrb
        ;; x
        local.get $ptra
        i32.load
        local.get $ptrb
        i32.load

        i32.sub
        call $iabs
        i64.extend_i32_s
        i64.const 1
        i64.add
        ;; y
        local.get $ptra
        i32.const 4
        i32.add
        i32.load
        local.get $ptrb
        i32.const 4
        i32.add
        i32.load

        i32.sub
        call $iabs
        i64.extend_i32_s
        i64.const 1
        i64.add
        ;; math!!!
        i64.mul
    )

    (func $biggestpair (result i64)
        (local $ai i32)
        (local $bi i32)
        (local $max i64)
        (local $temp i64)
        (loop $aloop
            local.get $ai
            i32.const 1
            i32.add
            local.set $bi
            (loop $bloop
                (block $checks
                    local.get $ai
                    local.get $bi
                    call $nodeareas
                    local.tee $temp
                    local.get $max
                    i64.le_u
                    br_if $checks
                    ;; smallest known pair :fire:
                    local.get $temp
                    local.set $max
                )
                local.get $bi
                i32.const 1
                i32.add
                local.tee $bi
                global.get $nodecount
                i32.lt_u
                br_if $bloop
            )
            local.get $ai
            i32.const 1
            i32.add
            local.tee $ai
            global.get $nodecount
            i32.const 1
            i32.sub
            i32.lt_u
            br_if $aloop
        )
        local.get $max
    )

    (global $nodecount (mut i32) (i32.const 0))
    (func (export "run") (result i64)
        (local $memp i32)
        (local $i i32)
        (local $ai i32)
        (local $bi i32)
        (local $ag i32)
        (local $bg i32)
        (local $nextgroup i32)
        (local $xx_i i32)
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
                ;; read 3 numbers
                ;; #1
                local.get $memp
                call $readnum
                i32.store
                ;; #2
                local.get $memp
                i32.const 4
                i32.add
                call $readnum
                i32.store
                ;; get ready for the next one
                local.get $memp
                i32.const 8
                i32.add
                local.set $memp
                global.get $nodecount
                i32.const 1
                i32.add
                global.set $nodecount
                br $readloopi
            )
        )
        global.get $nodecount
        call $log

        call $biggestpair

    )
)