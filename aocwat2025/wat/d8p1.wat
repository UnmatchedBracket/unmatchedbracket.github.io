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

    (func $nodedistances (param $a i32) (param $b i32) (result i64)
        (local $temp i64)
        (local $ptra i32)
        (local $ptrb i32)
        local.get $a
        i32.const 14
        i32.mul
        local.set $ptra
        local.get $b
        i32.const 14
        i32.mul
        local.set $ptrb
        ;; x
        local.get $ptra
        i32.load
        local.get $ptrb
        i32.load

        i32.sub
        i64.extend_i32_s
        local.tee $temp
        local.get $temp
        i64.mul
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
        i64.extend_i32_s
        local.tee $temp
        local.get $temp
        i64.mul
        ;; z
        local.get $ptra
        i32.const 8
        i32.add
        i32.load
        local.get $ptrb
        i32.const 8
        i32.add
        i32.load

        i32.sub
        i64.extend_i32_s
        local.tee $temp
        local.get $temp
        i64.mul
        ;; math!!!
        i64.add
        i64.add
        ;; i'm just comparing oops
        ;; f64.convert_i64_u
        ;; f64.sqrt
    )

    (func $memaddrofpair (param $a i32) (param $b i32) (result i32)
        (block $swap
            local.get $a
            local.get $b
            i32.le_u
            br_if $swap
            local.get $a
            local.get $b
            local.set $a
            local.set $b
        )
        i32.const 0x4000
        local.get $a
        local.get $b
        global.get $nodecount
        i32.mul
        i32.add
        i32.add
    )

    (func $nextbestpair (result i32 i32)
        (local $ai i32)
        (local $bi i32)
        (local $mina i32) ;; not a hollower
        (local $minb i32)
        (local $mind i64)
        (local $temp i64)
        i64.const 0x7fffffffffffffff
        local.set $mind
        (loop $aloop
            local.get $ai
            i32.const 1
            i32.add
            local.set $bi
            (loop $bloop
                (block $checks
                    local.get $ai
                    local.get $bi
                    call $memaddrofpair
                    i32.load8_u
                    br_if $checks
                    ;; the actual epic checking
                    local.get $ai
                    local.get $bi
                    call $nodedistances
                    local.tee $temp
                    local.get $mind
                    i64.ge_u
                    br_if $checks
                    ;; smallest known pair :fire:
                    local.get $ai
                    local.get $bi
                    local.get $temp
                    local.set $mind
                    local.set $minb
                    local.set $mina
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
        local.get $mina
        local.get $minb
        call $memaddrofpair
        i32.const 1
        i32.store8
        local.get $mina
        local.get $minb
    )

    (func $memaddrofgroup (param $n i32) (result i32)
        ;; i'm so lazy fr
        local.get $n
        i32.const 14
        i32.mul
        i32.const 12
        i32.add
    )

    (func $memaddrofsum (param $n i32) (result i32)
        local.get $n
        i32.const 2
        i32.mul
        i32.const 0x4000
        i32.add
    )

    (global $nodecount (mut i32) (i32.const 0))
    (func (export "run") (result i32)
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
                ;; #3
                local.get $memp
                i32.const 8
                i32.add
                call $readnum
                i32.store
                ;; group
                local.get $memp
                i32.const 12
                i32.add
                i32.const 0
                i32.store16
                ;; debug halp
                ;; local.get $memp
                ;; i32.load
                ;; local.get $memp
                ;; i32.const 4
                ;; i32.add
                ;; i32.load
                ;; local.get $memp
                ;; i32.const 8
                ;; i32.add
                ;; i32.load
                ;; call $log3
                ;; get ready for the next one
                local.get $memp
                i32.const 14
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

        i32.const 1
        local.set $nextgroup
        (loop $main
            call $nextbestpair
            local.set $ai
            local.set $bi

            local.get $ai
            call $memaddrofgroup
            i32.load16_u
            local.set $ag
            local.get $bi
            call $memaddrofgroup
            i32.load16_u
            local.set $bg

            (block $switch
                (block $00
                    ;; if they're both 0 assign a new group
                    local.get $ag
                    local.get $bg
                    i32.add
                    i32.eqz ;; this is me forgetting that br_if treats any nonzero number as true
                    i32.eqz ;; but i'm leaving it in for the funny
                    br_if $00
                    ;; g(a)=g(b)=nextgroup
                    local.get $ai
                    call $memaddrofgroup
                    local.get $nextgroup
                    i32.store16
                    local.get $bi
                    call $memaddrofgroup
                    local.get $nextgroup
                    i32.store16

                    local.get $nextgroup
                    i32.const 1
                    i32.add
                    local.set $nextgroup
                    ;; no fallthrough
                    br $switch
                )
                (block $0X
                    ;; if we're at this point clearly a and b are not both in group 0
                    ;; so just check a for this case
                    local.get $ag
                    ;; no funny today
                    br_if $0X
                    ;; this one's simple - just set a's group to b's
                    local.get $ai ;; load a's memaddr first so it's before the data
                    call $memaddrofgroup
                    local.get $bi
                    call $memaddrofgroup
                    i32.load16_u
                    i32.store16
                    ;; no fallthrough
                    br $switch
                )
                (block $X0
                    ;; mirror case
                    local.get $bg
                    br_if $X0
                    ;; b become a
                    local.get $bi
                    call $memaddrofgroup
                    local.get $ai
                    call $memaddrofgroup
                    i32.load16_u
                    i32.store16
                    ;; no fallthrough
                    br $switch
                )
                ;; no need to do the fancy if ag=bg
                local.get $ag
                local.get $bg
                i32.eq
                br_if $switch
                ;; ooooooh boy this is the tricky case
                ;; if we're here we have two valid groups
                ;; time to set everything with group a to group b
                ;; i love logging
                local.get $ai
                local.get $bi
                call $log2
                local.get $ag
                local.get $bg
                call $log2
                ;; ok now go
                i32.const 0
                local.set $xx_i
                (loop $XX
                    (block $replace
                        local.get $xx_i
                        call $memaddrofgroup
                        i32.load16_u
                        local.get $ag
                        i32.ne
                        br_if $replace
                        local.get $xx_i
                        call $memaddrofgroup
                        local.get $bg
                        i32.store16
                    )
                    local.get $xx_i
                    i32.const 1
                    i32.add
                    local.tee $xx_i
                    global.get $nodecount
                    i32.lt_u
                    br_if $XX
                )
            )

            local.get $i
            i32.const 1
            i32.add
            local.tee $i
            i32.const 1000
            i32.lt_u
            br_if $main
        )
        ;; local.get $nodecount
        ;; i32.const 0
        ;; i32.const 2
        ;; call $nodedistances
        ;; call $log

        ;; call $nextbestpair
        ;; call $log2
        ;; call $nextbestpair
        ;; call $log2

        ;; clear the way for sums
        i32.const 0
        local.set $i
        (loop $clear
            local.get $i
            call $memaddrofsum
            i32.const 0
            i32.store16
        
            local.get $i
            i32.const 1
            i32.add
            local.tee $i
            local.get $nextgroup
            i32.lt_u
            br_if $clear
        )
        ;; and sum!
        i32.const 0
        local.set $i
        (loop $sum
            local.get $i
            call $memaddrofgroup
            i32.load16_u
            call $memaddrofsum
            local.tee $temp
            local.get $temp
            i32.load16_u
            i32.const 1
            i32.add
            i32.store16
        
            local.get $i
            i32.const 1
            i32.add
            local.tee $i
            global.get $nodecount
            i32.lt_u
            br_if $sum
        )
        ;; and now FINALLY, time to find the biggest three
        local.get $nextgroup
        call $biggestgroup
        local.get $nextgroup
        call $biggestgroup
        local.get $nextgroup
        call $biggestgroup
        i32.mul
        i32.mul
    )

    (func $biggestgroup (param $groupcount i32) (result i32)
        (local $i i32)
        (local $maxi i32)
        (local $maxv i32)
        (local $temp i32)
        i32.const 1
        local.set $i
        (loop $loop
            local.get $i
            call $memaddrofsum
            i32.load16_u
            local.tee $temp
            (block $lt (param i32)
                local.get $maxv
                i32.le_u
                br_if $lt
                ;; smallest woo
                local.get $i
                local.set $maxi
                local.get $temp
                local.set $maxv
            )

            local.get $i
            i32.const 1
            i32.add
            local.tee $i
            local.get $groupcount
            i32.lt_u
            br_if $loop
        )
        ;; clear so we don't get the same thing next time
        local.get $maxi
        call $memaddrofsum
        i32.const 0
        i32.store16
        ;; ok now have number
        local.get $maxv
    )
)