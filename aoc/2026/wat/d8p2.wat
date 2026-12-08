(module
    (import "console" "log" (func $log (param i32)))
    (import "console" "log" (func $log64 (param i64)))
    (import "console" "log" (func $log2 (param i32 i32)))
    (import "console" "log" (func $log3 (param i32 i32 i32)))
    (import "console" "log" (func $log4 (param i32 i32 i32 i32)))
    (memory (export "inputmem") 16)
    (global $p (mut i32) (i32.const -1))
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
    (func $eval (param $n i64) (result i32)
        (local $group i64)
        ;; local.get $n
        ;; call $log
        (block $base
            local.get $n
            global.get $seedlen
            i64.extend_i32_u
            i64.ge_u
            br_if $base
            ;; just load it from the password
            local.get $n
            i32.wrap_i64
            i32.const 6
            i32.add
            i32.load8_u
            return
        )

        i64.const 1
        local.set $group
        local.get $n
        global.get $seedlen
        i64.extend_i32_u
        i64.sub
        local.set $n
        (loop $findthegroup
            ;; local.get $n
            ;; local.get $group
            ;; call $log2
            (block $phillip
                local.get $n
                local.get $group
                i64.ge_u
                br_if $phillip
                ;; in this group - do some flippin
                local.get $group
                local.get $n
                i64.sub
                i64.const 1
                i64.sub
                ;; we now have index within the group - recurse
                local.get $group
                i64.const 1
                i64.sub
                i64.add
                call $eval
                return
            )
            ;; not in this group - shift n down
            local.get $n
            local.get $group
            i64.sub
            local.set $n
            ;; inc and loop
            local.get $group
            i64.const 1
            i64.add
            local.set $group
            br $findthegroup
        )
        unreachable
    )

    (global $seedlen (mut i32) (i32.const -1))
    (func (export "run") (result i32 i32)
        (local $start i64)
        (local $i i32)
        (local $len i32)
        i32.const 5 ;; different than every other day because the first bit of text is fixed
        global.set $p

        (loop $seedloop
            global.get $seedlen
            i32.const 1
            i32.add
            global.set $seedlen
            call $read
            i32.const 10 ;; \n
            i32.ne
            br_if $seedloop
        )

        ;; skip text
        global.get $p
        i32.const 16
        i32.add
        global.set $p
        ;; get password start
        call $readnum
        i32.const 1 ;; we zero-indexed here
        i32.sub
        i64.extend_i32_u ;; super secure protocols fr fr
        i64.const 100000000000000
        i64.add
        local.set $start
        ;; skip text
        global.get $p
        i32.const 17
        i32.add
        global.set $p
        ;; get len
        call $readnum
        local.set $len

        (loop $seek
            ;; store addr first
            i32.const 0x40
            local.get $i
            i32.add
            ;; then eval
            local.get $start
            local.get $i
            i64.extend_i32_u
            i64.add
            call $eval

            i32.store8
            ;; loop inc and check
            local.get $i
            i32.const 1
            i32.add
            local.tee $i
            local.get $len
            i32.le_u
            br_if $seek
        )

        i32.const 0x40
        local.get $len
    )
)