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

    (func $memaddrofnode (param $n i32) (result i32)
        ;; simple as dirt but i'm lazy
        local.get $n
        i32.const 8
        i32.mul
    )

    (func $areaofpair (param $a i32) (param $b i32) (result i64)
        ;; x
        local.get $a
        call $memaddrofnode
        i32.load
        local.get $b
        call $memaddrofnode
        i32.load

        i32.sub
        call $iabs
        i64.extend_i32_s
        i64.const 1
        i64.add
        ;; y
        local.get $a
        call $memaddrofnode
        i32.const 4
        i32.add
        i32.load
        local.get $b
        call $memaddrofnode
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

    (func $memaddrofpairflag (param $a i32) (param $b i32) (result i32)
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

    (func $biggestpair (result i32 i32)
        (local $ai i32)
        (local $bi i32)
        (local $maxa i32) ;; DEFINITELY not a hollower
        (local $maxb i32)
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
                    call $memaddrofpairflag
                    i32.load8_u
                    br_if $checks
                    ;; the actual epic checking
                    local.get $ai
                    local.get $bi
                    call $areaofpair
                    local.tee $temp
                    local.get $max
                    i64.le_u
                    br_if $checks
                    ;; smallest known pair :fire:
                    local.get $ai
                    local.get $bi
                    local.get $temp
                    local.set $max
                    local.set $maxb
                    local.set $maxa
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
        local.get $maxa
        local.get $maxb
        call $memaddrofpairflag
        i32.const 1
        i32.store8
        local.get $maxa
        local.get $maxb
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

        (loop $thisblocksucks
            call $biggestpair
            local.set $ai
            local.set $bi
            ;; check it
            local.get $ai
            local.get $bi
            call $isthispairvalid
            i32.eqz
            br_if $thisblocksucks
        )
        local.get $ai
        local.get $bi
        call $log2
        local.get $ai
        local.get $bi
        call $areaofpair
    )

    (func $inrange (param $min i32) (param $max i32) (param $x i32) (result i32)
        (block $less
            local.get $x
            local.get $min
            i32.gt_u
            br_if $less
            i32.const -1
            return
        )
        (block $more
            local.get $x
            local.get $max
            i32.lt_u
            br_if $more
            i32.const 1
            return
        )
        i32.const 0
    )

    (func $isthispairvalid (param $a i32) (param $b i32) (result i32)
        (local $box_x1 i32)
        (local $box_x2 i32)
        (local $box_y1 i32)
        (local $box_y2 i32)
        (local $segment_i i32)
        (local $line_x1 i32)
        (local $line_x2 i32)
        (local $line_y1 i32)
        (local $line_y2 i32)
        ;; prepare x
        local.get $a
        call $memaddrofnode
        i32.load
        local.set $box_x1
        local.get $b
        call $memaddrofnode
        i32.load
        local.set $box_x2
        (block $swap
            local.get $box_x1
            local.get $box_x2
            i32.le_u
            br_if $swap
            local.get $box_x1
            local.get $box_x2
            local.set $box_x1
            local.set $box_x2
        )
        ;; and y
        local.get $a
        call $memaddrofnode
        i32.const 4
        i32.add
        i32.load
        local.set $box_y1
        local.get $b
        call $memaddrofnode
        i32.const 4
        i32.add
        i32.load
        local.set $box_y2
        (block $swap
            local.get $box_y1
            local.get $box_y2
            i32.le_u
            br_if $swap
            local.get $box_y1
            local.get $box_y2
            local.set $box_y1
            local.set $box_y2
        )
        ;; and now check every line
        (loop $everyline
            local.get $segment_i
            call $memaddrofnode
            i32.load
            local.set $line_x1
            local.get $segment_i
            i32.const 1
            i32.add
            call $memaddrofnode
            i32.load
            local.set $line_x2
            ;; and y
            local.get $segment_i
            call $memaddrofnode
            i32.const 4
            i32.add
            i32.load
            local.set $line_y1
            local.get $segment_i
            i32.const 1
            i32.add
            call $memaddrofnode
            i32.const 4
            i32.add
            i32.load
            local.set $line_y2
            (block $linechecks
                (block $vert
                    local.get $line_x1
                    local.get $line_x2
                    i32.ne
                    br_if $vert
                    ;; is this vertical line in the box?
                    local.get $box_x1
                    local.get $box_x2
                    local.get $line_x1
                    call $inrange
                    br_if $linechecks
                    ;; yes. if the line changes sides at all we're doomed
                    local.get $box_y1
                    local.get $box_y2
                    local.get $line_y1
                    call $inrange
                    local.get $box_y1
                    local.get $box_y2
                    local.get $line_y2
                    call $inrange
                    i32.eq
                    br_if $linechecks
                    ;; we're doomed
                    i32.const 101010
                    local.get $segment_i
                    call $log2
                    i32.const 0
                    return
                )
                ;; is this horizontal line in the box?
                local.get $box_y1
                local.get $box_y2
                local.get $line_y1
                call $inrange
                br_if $linechecks
                ;; yes. if the line changes sides at all we're doomed
                local.get $box_x1
                local.get $box_x2
                local.get $line_x1
                call $inrange
                local.get $box_x1
                local.get $box_x2
                local.get $line_x2
                call $inrange
                i32.eq
                br_if $linechecks
                ;; we're doomed
                i32.const 202020
                local.get $segment_i
                call $log2
                i32.const 0
                return
            )
            local.get $segment_i
            i32.const 1
            i32.add
            local.tee $segment_i
            global.get $nodecount
            i32.lt_u
            br_if $everyline
        )
        ;; if all that passes we're good
        i32.const 1
    )
)