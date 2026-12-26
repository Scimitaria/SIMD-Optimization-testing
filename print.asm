.align 4
.section __TEXT,__cstring,cstring_literals
  s2_fmt: .asciz "%.7f\n"
.text
//Prints X19
//X27 is array length
.global _print
_print:
  STP X28, X30, [SP, -32]!
  MOV X28, SP

  MOV X20,0 //byte offset
  print_loop:
    LDR W2, [X19, X20]
    BL _itoa
    ADD X20, X20, 4
    CMP X20, X27
    B.LT print_loop
  BL _newline

  LDP X28, X30, [SP], 32
  RET

.global _print_FP
_print_FP:
  STP X28, X30, [SP, -32]!
  MOV X28, SP

  MOV X20,0 //byte offset
  print_FPloop:
    LDR S2, [X19, X20]
    BL _itoa_FP
    ADD X20, X20, 4
    CMP X20, X27
    B.LT print_FPloop

  LDP X28, X30, [SP], 32
  RET

//prints X2
.global _itoa
_itoa:
    SUB SP, SP, 32
    ADD X6, SP, 30
    MOV X7, 0
    MOV X8, 10

    itoa_loop:
        UDIV X9, X2, X8
        MSUB X10, X9, X8, X2
        ADD W10, W10, '0'
        STRB W10, [X6]
        SUB X6, X6, 1
        ADD X7, X7, 1
        MOV X2, X9
        CBNZ X2, itoa_loop

        ADD X6, X6, 1       //append
        MOV W11, 0x20       //w5=' '
        STRB W11, [X6, X7] //append newline to string
        ADD X7, X7, 1    //append

    print_res:
        MOV X1, X6
        MOV X0, 1
        MOV X2, X7
        MOV X16, 4
        SVC 0x80

    return:
        ADD SP, SP, 32
        RET
    
//prints S2
.global _itoa_FP
_itoa_FP:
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

.global _newline
_newline:
    SUB SP,SP,16

    MOV W8,0x0A
    strb W8, [sp]
    MOV X0, 1   //stdout
    MOV X1, SP //point to stack
    MOV X2, 1 //write 1 byte
    MOV X16,4//write
    SVC 0x80

    ADD SP,SP,16
    RET