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
    ;; ^ stdlib ^
    (func $readname (result i32)
        (local $num i32)
        (local $temp i32)
        (local $i i32)
        (loop $readloop
            (block $q
                call $read
                local.tee $temp
                i32.const 0x30
                i32.lt_u
                br_if $q

                local.get $temp
                local.get $i
                i32.const 13
                i32.mul
                i32.add
                local.tee $temp
                local.get $temp
                local.get $temp
                i32.mul
                i32.mul

                local.get $num
                i32.add
                local.set $num

                local.get $i
                i32.const 1
                i32.add
                local.set $i
                br $readloop
            )
        )
        local.get $num
    )

    (func $readsign (result i32)
        i32.const 0
        call $read
        i32.const 44
        i32.sub
        i32.sub
    )

    ;; types:
    ;; 0 - known position [5/4],[9/4]
    ;; 1 - offset of [5/2],[7/2] from object[9/4]
    ;; 2 - between object[5/4] and object[9/4]

    (global $objectcount (mut i32) (i32.const 0))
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
                call $readname
                local.tee $temp
                i32.eqz
                br_if $q
                ;; write it
                local.get $workp
                local.get $temp
                i32.store
                ;; "is"
                call $readname
                drop
                ;; what's next
                (block $cases
                    (block $at
                        call $peek
                        i32.const 97 ;; 'a'
                        i32.ne
                        br_if $at
                        ;; let's call that type 0
                        local.get $workp
                        i32.const 4
                        i32.add
                        i32.const 0
                        i32.store8
                        ;; "at N,N"
                        call $readname
                        drop

                        local.get $workp
                        i32.const 5
                        i32.add
                        call $readnum
                        local.tee $temp
                        i32.store

                        local.get $temp

                        local.get $workp
                        i32.const 9
                        i32.add
                        call $readnum
                        i32.store

                        br $cases
                    )
                    (block $between
                        call $peek
                        i32.const 98 ;; 'b'
                        i32.ne
                        br_if $between
                        ;; let's call that type 2
                        local.get $workp
                        i32.const 4
                        i32.add
                        i32.const 2
                        i32.store8
                        ;; "between X and X"
                        call $readname
                        drop

                        local.get $workp
                        i32.const 5
                        i32.add
                        call $readname
                        i32.store

                        call $readname
                        drop

                        local.get $workp
                        i32.const 9
                        i32.add
                        call $readname
                        i32.store

                        br $cases
                    )
                    ;; offset
                    ;; let's call that type 1
                    local.get $workp
                    i32.const 4
                    i32.add
                    i32.const 1
                    i32.store8
                    ;; first num
                    local.get $workp
                    i32.const 5
                    i32.add

                    call $readsign
                    call $readnum
                    i32.mul
                    i32.store16
                    ;; second num
                    local.get $workp
                    i32.const 7
                    i32.add

                    call $readsign
                    call $readnum
                    i32.mul
                    i32.store16
                    ;; "from"
                    call $readname
                    drop
                    ;; name
                    local.get $workp
                    i32.const 9
                    i32.add
                    call $readname
                    i32.store
                )
                local.get $workp
                i32.const 16
                i32.add
                local.set $workp
                global.get $objectcount
                i32.const 1
                i32.add
                global.set $objectcount
                br $readloop
            )
        )
    )

    (func $getptr (param $n i32) (result i32)
        i32.const 0x8000
        i32.const 16
        local.get $n
        i32.mul
        i32.add
    )

    (func $eval (param $id i32) (result i32 i32)
        (local $i i32)
        (local $temp i32)
        (local $x1 i32)
        (local $y1 i32)
        (local $x2 i32)
        (local $y2 i32)
        (loop $ireallyhopethisfindsit
            (block $isthisit
                local.get $i
                call $getptr
                i32.load
                local.get $id
                i32.ne
                br_if $isthisit
                ;; THIS IS IT BOIIIIIIS
                local.get $i
                call $getptr
                i32.const 4
                i32.add
                i32.load8_u
                local.tee $temp
                (block $offset (param i32)
                    i32.const 1
                    i32.ne
                    br_if $offset
                    ;; 1
                    local.get $i
                    call $getptr
                    i32.const 9
                    i32.add
                    i32.load
                    call $eval
                    ;; y first because stack
                    local.get $i
                    call $getptr
                    i32.const 7
                    i32.add
                    i32.load16_s
                    i32.add
                    local.set $y1
                    ;; then x
                    local.get $i
                    call $getptr
                    i32.const 5
                    i32.add
                    i32.load16_s
                    i32.add
                    local.set $x1
                    ;; then write it
                    ;; const
                    local.get $i
                    call $getptr
                    i32.const 4
                    i32.add
                    i32.const 0
                    i32.store8
                    ;; x
                    local.get $i
                    call $getptr
                    i32.const 5
                    i32.add
                    local.get $x1
                    i32.store
                    ;; y
                    local.get $i
                    call $getptr
                    i32.const 9
                    i32.add
                    local.get $y1
                    i32.store
                )
                (block $between
                    local.get $temp
                    i32.const 2
                    i32.ne
                    br_if $between
                    ;; first one
                    local.get $i
                    call $getptr
                    i32.const 5
                    i32.add
                    i32.load
                    call $eval
                    local.set $y1
                    local.set $x1
                    ;; second one
                    local.get $i
                    call $getptr
                    i32.const 9
                    i32.add
                    i32.load
                    call $eval
                    local.set $y2
                    local.set $x2
                    ;; then write it
                    ;; const
                    local.get $i
                    call $getptr
                    i32.const 4
                    i32.add
                    i32.const 0
                    i32.store8
                    ;; x
                    local.get $i
                    call $getptr
                    i32.const 5
                    i32.add
                    local.get $x1
                    local.get $x2
                    i32.add
                    i32.const 2
                    i32.div_u
                    i32.store
                    ;; y
                    local.get $i
                    call $getptr
                    i32.const 9
                    i32.add
                    local.get $y1
                    local.get $y2
                    i32.add
                    i32.const 2
                    i32.div_u
                    i32.store
                )
                ;; by the time it gets here it should be a static entry
                local.get $i
                call $getptr
                i32.const 5
                i32.add
                i32.load
                local.get $i
                call $getptr
                i32.const 9
                i32.add
                i32.load
                return
            )
            ;; loop inc and check
            local.get $i
            i32.const 1
            i32.add
            local.tee $i
            global.get $objectcount
            i32.lt_u
            br_if $ireallyhopethisfindsit
        )
        ;; ummmmmm
        ;; aaaaaaaaaaa
        ;; panic panic panic
        unreachable
    )

    (func (export "run") (result i32 i32)
        (local $temp i32)
        call $loaddata

        i32.const 8871444 ;; "SHOVEL"
        call $eval
    )
)