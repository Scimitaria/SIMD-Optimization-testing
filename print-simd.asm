.global _main
.align 4

.section __TEXT,__cstring,cstring_literals
  v16_fmt: .asciz "V2.16b: [%3d, %3d, %3d, %3d, %3d, %3d, %3d, %3d, %3d, %3d, %3d, %3d, %3d, %3d, %3d, %3d]\n"
  v8b_fmt: .asciz "V2.8b: [%3d, %3d, %3d, %3d, %3d, %3d, %3d, %3d]\n"
  v8h_fmt: .asciz "V2.8h: [%3d, %3d, %3d, %3d, %3d, %3d, %3d, %3d]\n"
  v4f_fmt: .asciz "V2.4s: [%.3f, %.3f, %.3f, %.3f]\n"
  v4_fmt: .asciz "V2.4s: [%3d, %3d, %3d, %3d]\n"
  s4_fmt: .asciz "S2.4b: [%3d, %3d, %3d, %3d]\n"
  s2_fmt: .asciz "S2: [%.7f]\n"
  b2_fmt: .asciz "B2: [%3d]\n"
.text
.global _print_V16b
_print_V16b:
    stp     x28, x30, [sp, #-16]!
    mov     x28, sp

    sub     sp, sp, 144

    str     q2, [sp, 128]

    ldrb    w1, [sp, 128]
    str     x1, [sp, #0]
    ldrb    w1, [sp, 129]
    str     x1, [sp, #8]
    ldrb    w1, [sp, 130]
    str     x1, [sp, #16]
    ldrb    w1, [sp, 131]
    str     x1, [sp, #24]
    ldrb    w1, [sp, 132]
    str     x1, [sp, #32]
    ldrb    w1, [sp, 133]
    str     x1, [sp, #40]
    ldrb    w1, [sp, 134]
    str     x1, [sp, #48]
    ldrb    w1, [sp, 135]
    str     x1, [sp, #56]
    ldrb    w1, [sp, 136]
    str     x1, [sp, #64]
    ldrb    w1, [sp, 137]
    str     x1, [sp, #72]
    ldrb    w1, [sp, 138]
    str     x1, [sp, #80]
    ldrb    w1, [sp, 139]
    str     x1, [sp, #88]
    ldrb    w1, [sp, 140]
    str     x1, [sp, #96]
    ldrb    w1, [sp, 141]
    str     x1, [sp, 104]
    ldrb    w1, [sp, 142]
    str     x1, [sp, 112]
    ldrb    w1, [sp, 143]
    str     x1, [sp, 120]

    adrp    x0, v16_fmt@PAGE
    add     x0, x0, v16_fmt@PAGEOFF
    bl      _printf

    add     sp, sp, 144

    mov     w0, #0
    ldp     x28, x30, [sp], #16
    ret

.global _print_V8h
_print_V8h:
    // Save frame pointer and link register (16-byte aligned)
    stp     x28, x30, [sp, #-16]!
    mov     x28, sp

    sub     sp, sp, 144

    // 2. Store the 8-byte vector (q2 / v2.8h) to our temp buffer
    str     q2, [sp, 128]

    // 3. Load each byte and store it as a 16-byte slot for printf's variadic args
    ldrb    w1, [sp, 128]
    str     x1, [sp, #0]
    ldrb    w1, [sp, 129]
    str     x1, [sp, #8]
    ldrb    w1, [sp, 130]
    str     x1, [sp, #16]
    ldrb    w1, [sp, 131]
    str     x1, [sp, #24]
    ldrb    w1, [sp, 132]
    str     x1, [sp, #32]
    ldrb    w1, [sp, 133]
    str     x1, [sp, #40]
    ldrb    w1, [sp, 134]
    str     x1, [sp, #48]
    ldrb    w1, [sp, 135]
    str     x1, [sp, #56]

    // 4. Load format string into x0 and call _printf
    adrp    x0, v8h_fmt@PAGE
    add     x0, x0, v8h_fmt@PAGEOFF
    bl      _printf

    // 5. Restore stack pointer
    add     sp, sp, 144

    // Exit cleanly
    ldp     x28, x30, [sp], #16
    ret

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
    adrp    x0, v8b_fmt@PAGE
    add     x0, x0, v8b_fmt@PAGEOFF
    bl      _printf

    // 5. Restore stack pointer
    add     sp, sp, #80

    // Exit cleanly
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
    sub     sp, sp, 16

    fcvt    d0, s2
    str     d0, [sp]

    adrp    x0, s2_fmt@PAGE
    add     x0, x0, s2_fmt@PAGEOFF
    bl      _printf

    add     sp, sp, 16
    mov     w0, #0
    ldp     x28, x30, [sp], #16
    RET

.global _print_S4b
_print_S4b:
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

    adrp    x0, s4_fmt@PAGE
    add     x0, x0, s4_fmt@PAGEOFF
    bl      _printf

    add     sp, sp, 32
    mov     w0, #0
    ldp     x28, x30, [sp], #16
    ret

.global _print_V4s
_print_V4s:
    stp     x28, x30, [sp, #-16]!
    mov     x28, sp
    sub     sp, sp, 80

    str     d2, [sp, #64]

    umov    w0, v2.s[0]
    umov    w1, v2.s[1]
    umov    w2, v2.s[2]
    umov    w3, v2.s[3]

    stp     x0, x1, [sp]        // arg 1 and arg 2
    stp     x2, x3, [sp, #16]   // arg 3 and arg 4

    adrp    x0, v4_fmt@PAGE
    add     x0, x0, v4_fmt@PAGEOFF
    bl      _printf

    add     sp, sp, 80
    mov     w0, #0
    ldp     x28, x30, [sp], #16
    ret

.global _print_V4s_FP
_print_V4s_FP:
    stp     x29, x30, [sp, #-16]!
    mov     x29, sp
    sub     sp, sp, #32

    mov     s0, v2.s[0]
    mov     s1, v2.s[1]
    mov     s2, v2.s[2]
    mov     s3, v2.s[3]

    fcvt    d0, s0
    fcvt    d1, s1
    fcvt    d2, s2
    fcvt    d3, s3

    stp     d0, d1, [sp]
    stp     d2, d3, [sp, #16]

    adrp    x0, v4f_fmt@PAGE
    add     x0, x0, v4f_fmt@PAGEOFF
    bl      _printf

    add     sp, sp, #32
    ldp     x29, x30, [sp], #16
    ret