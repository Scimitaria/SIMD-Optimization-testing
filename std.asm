.data
  c: .space 64
  d: .space 16
  e: .space 128
.text
  a: .word 4,2,5,8,6,3,7,1
  b: .word 9,5,2,3,7,8,4,6
  a_16: .word 4,2,5,8,6,3,7,1,7,5,2,4,8,3,6,1
  b_16: .word 9,5,2,3,7,8,4,6,2,5,3,4,9,7,8,6
//.global _main
_main:
  STP X29, X30, [SP, -32]!
  STP X19, X20, [SP, 16]
  STR X27, [SP, 32] // save callee-saved registers
  MOV X29, SP

  BL _Add_ASM_
  ADRP X19, c@PAGE
  ADD  X19, X19, c@PAGEOFF
  MOV  X27, 64 //array length (16*4)
  BL _print

  BL _Shift_ASM_
  BL _print

  BL _Mult_ASM_
  BL _print

  BL _Mean_ASM_
  BL _itoa_FP

  BL _Cor_ASM_
  BL _itoa_FP

  BL _Trace_ASM_
  BL _itoa

  BL _Dot_ASM_
  BL _itoa

  BL _MinMax_ASM_
  MOV X2,X4
  BL _itoa
  MOV X2,X5
  BL _itoa
  BL _newline

  BL _Trans_ASM_
  BL _print

  BL _Sort_ASM_
  BL _print

  BL _MatMul_ASM_
  ADRP X19, d@PAGE
  ADD  X19, X19, d@PAGEOFF
  MOV X27, 16
  BL _print

  BL _Invert_ASM_
  ADRP X19, c@PAGE
  ADD  X19, X19, c@PAGEOFF
  MOV X27, 64
  BL _print_FP

  MOV W0, 0 // exit status
  LDR X27, [SP, 32]
  LDP X19, X20, [SP, 16]
  LDP X29, X30, [SP], 32
  RET

.global _Add_ASM_
_Add_ASM_:
    ADR  X9, a_16
    ADR  X10, b_16
    ADRP X11, c@PAGE
    ADD  X11, X11, c@PAGEOFF
    MOV  X12, 0

  add_loop:
    LDR W3, [X9, X12]
    LDR W4, [X10, X12]

    ADD W2, W3, W4
    STR W2, [X11, X12]

    ADD X12, X12, 4
    CMP X12, 64
    B.LT add_loop
  RET

.global _Shift_ASM_
  s: .word 3,6,2,4,2,3,1,5
  s_16: .word 3,6,2,4,2,3,1,5,4,1,2,4,1,5,3,7
_Shift_ASM_:
    ADR  X9, a_16
    ADR  X10, s_16
    ADRP X11, c@PAGE
    ADD  X11, X11, c@PAGEOFF
    MOV  X12, 0

  shift_loop:
    LDR W3, [X9, X12]
    LDR W4, [X10, X12]

    LSL W2, W3, W4
    STR W2, [X11, X12]

    ADD X12, X12, 4
    CMP X12, 64
    B.LT shift_loop
  RET

.global _Mult_ASM_
_Mult_ASM_:
    ADR  X9, a_16
    ADR  X10, b_16
    ADRP X11, c@PAGE
    ADD  X11, X11, c@PAGEOFF
    MOV  X12, 0

  mult_loop:
    LDR W3, [X9, X12]
    LDR W4, [X10, X12]

    MUL W2, W3, W4
    STR W2, [X11, X12]

    ADD X12, X12, 4
    CMP X12, 64
    B.LT mult_loop
  RET

.global _Mean_ASM_
_Mean_ASM_:
  ADR  X9, a_16

  FMOV S0, 16.0
  FMOV S2, 0.0

  MOV  X12, 0
  mean_loop:
    LDR W0, [X9, X12]
    SCVTF S1, W0

    FADD S2, S2, S1

    ADD X12, X12, 4
    CMP X12, 64
    B.LT mean_loop

  FDIV S2, S2, S0

  RET

.global _Trace_ASM_
_Trace_ASM_:
  ADR  X9, a_16
  MOV  X2, 0

  MOV  X0, 0
  trace_loop:
    ADD X3, X0, X0, LSL 2 // i + 4*i
    LDR W1, [X9, X3] // A[i+4*i]

    ADD X2, X2, W1, UXTW

    ADD X0, X0, 4
    CMP X0, 16
    B.LT trace_loop
  RET

.global _Dot_ASM_
_Dot_ASM_:
  ADR  X9, a_16
  ADR  X10, b_16
  MOV  X2, 0

  MOV  X12, 0
  dot_loop:
    LDR W3, [X9, X12]
    LDR W4, [X10, X12]

    MADD W2, W4, W3, W2

    ADD X12, X12, 4
    CMP X12, 64
    B.LT dot_loop
  RET

.global _MinMax_ASM_
_MinMax_ASM_:
  ADR X0, a_16
  MOV X4, 255 // min
  MOV X5, 0  // max

  MOV X1, 0
  minmax_loop:
    LDR W6, [X0, X1] //X6 = a[X1]

    //update min
    CMP X6, X4
    B.GE 8
    MOV X4, X6

    //update max
    CMP X6, X5
    B.LE 8
    MOV X5, X6

    ADD X1,X1,4
    CMP X1,64
    B.LT minmax_loop
  RET

.global _Cor_ASM_
_Cor_ASM_:
  ADR  X3, a_16
  ADR  X4, b_16

  FMOV S0, 0.0 //sum_x
  FMOV S1, 0.0 //sum_y
  FMOV S2, 0.0 //sum_xx
  FMOV S3, 0.0 //sum_yy
  FMOV S4, 0.0 //sum_xy

  FMOV S5, 16.0 //n

  MOV X0, 0 //i
  cor_loop:
    LDR W1, [X3, X0]
    SCVTF S6, W1 //x[i]
    LDR W2, [X4, X0]
    SCVTF S7, W2 //y[i]

    FADD  S0, S0, S6
    FADD  S1, S1, S7
    FMADD S2, S6, S6, S2
    FMADD S3, S7, S7, S3
    FMADD S4, S6, S7, S4

    ADD X0, X0, 4
    CMP X0, 64
    B.LT cor_loop
  
  FMUL S4, S4, S5 // 16 * sum(xy)
  FMUL S8, S0, S1 // sum(x) * sum(y)
  FSUB S4, S4, S8 // rho numerator

  FMUL S2, S2, S5 // 16 * sum(xx)
  FMUL S0, S0, S0 // sum(x) * sum(x)
  FSUB S0, S2, S0 // 16 * sum(xx) - sum(x) * sum(x)
  FSQRT S0, S0 // sqrt(16 * sum(xx) - sum(x) * sum(x))

  FMUL S3, S3, S5 // 16 * sum(yy)
  FMUL S1, S1, S1 // sum(y) * sum(y)
  FSUB S1, S3, S1 // 16 * sum(yy) - sum(y) * sum(y)
  FSQRT S1, S1 // sqrt(16 * sum(yy) - sum(y) * sum(y))

  FMUL S0, S0, S1 // rho denominator
  FDIV S2, S4, S0 // rho

  RET

.global _Trans_ASM_
_Trans_ASM_:
  ADR  X9, a_16
  ADRP X10, c@PAGE
  ADD  X10, X10, c@PAGEOFF

  MOV X11, 4 // dim

  MOV X0, 0 // i
  trans_loop1:
    LSL X2, X0, 2 // i*4

    MOV X1, 0 // j
    trans_loop2:
      ADD X3, X2, X1      // i*4+j
      MADD X4, X1, X11, X0 // j*4+i

      LDR  W5, [X9, X4] // a[j*4+i]
      STR  W5, [X10,X3] // c[i*4+j] = a[j*4+i]

      ADD X1, X1, 4
      CMP X1, 16
      B.LT trans_loop2
    ADD X0, X0, 4
    CMP X0, 16
    B.LT trans_loop1
  RET

.global _MatMul_ASM_
_MatMul_ASM_:
  ADR  X9, a_16
  ADR  X10, b_16
  ADRP X11, d@PAGE
  ADD  X11, X11, d@PAGEOFF

  MOV  X12, 0//i
  matmul_i_loop:
    MOV X13, 0//k
    matmul_k_loop:
      // W0 = A[i*8 + k]
      LSL  X15, X12, #3 // i * c1
      ADD  X15, X15, X13
      LDR  W0, [X9, X15, LSL #2]

      MOV X14, 0//j
      matmul_j_loop:
        // W1 = B[k*2 + j]
        LSL  X15, X13, #1  // k * c2
        ADD  X15, X15, X14
        LDR  W1, [X10, X15, LSL #2]

        // C[i*2 + j] += W0 * W1
        LSL  X15, X12, #1  // i * c2
        ADD  X15, X15, X14
        LDR  W2, [X11, X15, LSL #2]
        MADD W2, W0, W1, W2  // W2 = W0*W1 + W2
        STR  W2, [X11, X15, LSL #2]

        ADD  X14, X14, #1
        CMP  X14, #2  // j < c2
        B.LT matmul_j_loop

      ADD X13, X13, #1
      CMP X13, #8  // k < c1
      B.LT matmul_k_loop

    ADD X12, X12, #1
    CMP X12, #2
    B.LT matmul_i_loop
  RET

.global _Invert_ASM_
_Invert_ASM_:
  ADR  X9, a_16
  //augmented matrix
  ADRP X10, e@PAGE
  ADD  X10, X10, e@PAGEOFF
  //inverted matrix
  ADRP X11, c@PAGE
  ADD  X11, X11, c@PAGEOFF

  MOV X17, 4 //n
  LSL X15, X17, 1 //w

  MOV X12, 0 //i
  invert_iloop1:
    MOV X13, 0 //j
    invert_jloop1:
      //i*n+j
      MADD X0, X12, X17, X13
      LDR W1, [X9, X0, LSL 2]
      SCVTF S0, W1
      //i*w+j
      MADD X0, X12, X15, X13
      STR S0, [X10, X0, LSL 2]

      // right half: 1.0 if i == j, else 0.0
      CMP X12, X13
      CSET W1, EQ
      SCVTF S0, W1
      ADD X2, X17, X13        // n+j
      MADD X0, X12, X15, X2   // i*w+n+j
      STR S0, [X10, X0, LSL #2]

      ADD X13, X13, 1
      CMP X13, X17
      B.LT invert_jloop1
    ADD X12, X12, 1
    CMP X12, X17
    B.LT invert_iloop1

  MOV X12, 0 //i
  invert_iloop2:
    MOV X4, X12 //pivot

    ADD X13, X12, 1 //j
    invert_jloop2:
      CMP X13, X17
      B.GE invert_pivot_done
      MADD X0, X13, X15, X12  // j*w+i
      LDR S0, [X10, X0, LSL #2]
      FABS S0, S0
      MADD X0, X4, X15, X12   // pivot*w+i
      LDR S1, [X10, X0, LSL #2]
      FABS S1, S1
      FCMP S0, S1
      CSEL X4, X13, X4, GT    // if (S0 > S1) pivot = j
      ADD X13, X13, #1
      B invert_jloop2
    invert_pivot_done:
      CMP X4, X12
      B.EQ invert_post_swap

      // swap_ranges(aug + i*w, aug + (i+1)*w, aug + pivot*w)
      MUL X0, X12, X15
      ADD X5, X10, X0, LSL #2   // first1 = &aug[i*w]
      MUL X0, X4, X15
      ADD X6, X10, X0, LSL #2   // first2 = &aug[pivot*w]
      MOV X7, X15               // count = w
    invert_swap:
      LDR S0, [X5]
      LDR S1, [X6]
      STR S1, [X5], #4        // store, then advance pointer
      STR S0, [X6], #4
      SUBS X7, X7, #1
      B.NE invert_swap

    invert_post_swap:
      MADD X0, X12, X15, X12    // i*w+i
      LDR S1, [X10, X0, LSL #2] // div
    MOV X13, #0
    invert_jloop3:
      MADD X0, X12, X15, X13 //i*w+j
      LDR S0, [X10, X0, LSL 2] //aug[i*w+j]
      FDIV S0, S0, S1 //aug[i*w+j] /= div
      STR S0, [X10, X0, LSL 2]

      ADD X13, X13, 1
      CMP X13, X15
      B.LT invert_jloop3

    MOV X13, 0 //j
    invert_jloop4:
      //if (j == i) continue
      CMP X12, X13
      B.EQ invert_post_elim

      //factor
      MADD X0, X13, X15, X12
      LDR S0, [X10, X0, LSL 2]

      MOV X14, 0 //k
      invert_kloop:
        MADD X0, X12, X15, X14
        LDR S1, [X10, X0, LSL 2]
        FMUL S1, S1, S0 //factor * aug[i*w+j]

        MADD X0, X13, X15, X14
        LDR S2, [X10, X0, LSL 2]
        FSUB S1, S2, S1
        STR S1, [X10, X0, LSL 2] //aug[r*w + j] -= factor * aug[i*w + j]

        ADD X14, X14, 1
        CMP X14, X15
        B.LT invert_kloop
      invert_post_elim:
      ADD X13, X13, 1
      CMP X13, X17
      B.LT invert_jloop4
    ADD X12, X12, 1
    CMP X12, X17
    B.LT invert_iloop2

  MOV X12, 0 //i
  invert_iloop3:
    MOV X13, 0 //j
    invert_jloop5:
      ADD X0, X13, X17 //n+j
      MADD X0, X12, X15, X0 //i*w+n+j
      LDR S0, [X10, X0, LSL 2]

      MADD X0, X12, X17, X13
      STR S0, [X11, X0, LSL 2] //B[i*n + j] = aug[i*w + n + j]

      ADD X13, X13, 1
      CMP X13, X17
      B.LT invert_jloop5
  ADD X12, X12, 1
  CMP X12, X17
  B.LT invert_iloop3

  RET

.global _Sort_ASM_
  d_16: .word 7,3,15,4,37,8,65,2,54,29,38,28,56,69,42,11
_Sort_ASM_:
  ADR X0,d_16
  ADRP X19, c@PAGE
  ADD  X19, X19, c@PAGEOFF

  MOV X3,0 //i
  sort_i_loop:
    MOV X1, 0 //rank
    LDR W5, [X0, X3]

    MOV X4, 0 //j
    sort_j_loop:
      LDR W6, [X0, X4]

      //compute rank
      CMP W5, W6
      B.LE 8
      ADD X1, X1, 4

      ADD X4, X4, 4
      CMP X4, 64
      B.LT sort_j_loop

    //store ranked value
    STR W5, [X19, X1]

    ADD X3, X3, 4
    CMP X3, 64
    B.LT sort_i_loop

  RET