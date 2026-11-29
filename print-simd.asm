.global _main
.align 4

.section __TEXT,__cstring,cstring_literals
  v8_fmt: .asciz "V2.8b: [%3d, %3d, %3d, %3d, %3d, %3d, %3d, %3d]\n"
  v4_fmt: .asciz "V2.4h: [%3d, %3d, %3d, %3d]\n"
  s2_fmt: .asciz "S2: [%3d, %3d, %3d, %3d]\n"
  b2_fmt: .asciz "B2: [%3d]\n"
.text
.global _print_V8b
_print_V8b:
    // Save frame pointer and link register (16-byte aligned)
    stp     x28, x30, [sp, #-16]!
    mov     x28, sp

    // ---------------------------------------------------------
    // Print v2.8b using printf
    // ---------------------------------------------------------
    // 1. Allocate 80 bytes on the stack (must be a multiple of 16):
    //    - [sp, #0..63]  : 8 variadic args * 8 bytes each = 64 bytes
    //    - [sp, #64..71] : temporary buffer to store d2
    sub     sp, sp, #80

    // 2. Store the 8-byte vector (d2 / v2.8b) to our temp buffer
    str     d2, [sp, #64]

    // 3. Load each byte and store it as an 8-byte slot for printf's variadic args
    ldrb    w1, [sp, #64]
    str     x1, [sp, #0]
    ldrb    w1, [sp, #65]
    str     x1, [sp, #8]
    ldrb    w1, [sp, #66]
    str     x1, [sp, #16]
    ldrb    w1, [sp, #67]
    str     x1, [sp, #24]
    ldrb    w1, [sp, #68]
    str     x1, [sp, #32]
    ldrb    w1, [sp, #69]
    str     x1, [sp, #40]
    ldrb    w1, [sp, #70]
    str     x1, [sp, #48]
    ldrb    w1, [sp, #71]
    str     x1, [sp, #56]

    // 4. Load format string into x0 and call _printf
    adrp    x0, v8_fmt@PAGE
    add     x0, x0, v8_fmt@PAGEOFF
    bl      _printf

    // 5. Restore stack pointer
    add     sp, sp, #80

    // Exit cleanly
    mov     w0, #0
    ldp     x28, x30, [sp], #16
    ret

.global _print_B2
_print_B2:
    stp     x28, x30, [sp, #-16]!
    mov     x28, sp
    sub     sp, sp, 16

    str     b2, [sp, #8]

    ldrb    w1, [sp, #8]
    str     x1, [sp, #0]

    adrp    x0, b2_fmt@PAGE
    add     x0, x0, b2_fmt@PAGEOFF
    bl      _printf

    add     sp, sp, 16
    mov     w0, #0
    ldp     x28, x30, [sp], #16
    ret

.global _print_S2
_print_S2:
    stp     x28, x30, [sp, #-16]!
    mov     x28, sp
    sub     sp, sp, 32

    str     b2, [sp, #32]

    ldrb    w1, [sp, #32]
    str     x1, [sp, #0]
    ldrb    w1, [sp, #33]
    str     x1, [sp, #8]
    ldrb    w1, [sp, #34]
    str     x1, [sp, #16]
    ldrb    w1, [sp, #35]
    str     x1, [sp, #24]

    adrp    x0, s2_fmt@PAGE
    add     x0, x0, s2_fmt@PAGEOFF
    bl      _printf

    add     sp, sp, 32
    mov     w0, #0
    ldp     x28, x30, [sp], #16
    ret

.global _print_V4h
_print_V4h:
    stp     x28, x30, [sp, #-16]!
    mov     x28, sp
    sub     sp, sp, 80

    str     d2, [sp, #64]

    umov    w0, v2.h[0]
    umov    w1, v2.h[1]
    umov    w2, v2.h[2]
    umov    w3, v2.h[3]

    stp     x0, x1, [sp]        // arg 1 and arg 2
    stp     x2, x3, [sp, #16]   // arg 3 and arg 4

    adrp    x0, v4_fmt@PAGE
    add     x0, x0, v4_fmt@PAGEOFF
    bl      _printf

    add     sp, sp, 80
    mov     w0, #0
    ldp     x28, x30, [sp], #16
    ret
