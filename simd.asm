.align 4

.zerofill __DATA,__bss,_inv,64,4
.text
//.global _main
_main:
  STP X29, X30, [SP, -32]!
  MOV X29, SP

  BL _Add_SIMD_
  BL _print_V16b

  BL _Shift_SIMD_
  BL _print_V16b

  BL _Mult_SIMD_
  BL _print_V16b

  BL _Mean_SIMD_
  BL _print_S2

  BL _Trace_SIMD_
  BL _print_B2

  BL _Dot_SIMD_
  BL _print_B2

  BL _Cor_SIMD_
  BL _print_S2

  BL _MinMax_SIMD_
  MOV V2.b[0], V8.b[0]
  BL _print_B2
  MOV V2.b[0], V9.b[0]
  BL _print_B2

  BL _Trans_SIMD_
  BL _print_V16b

  BL _Sort_SIMD_
  BL _print_V16b

  BL _MatMul_SIMD_
  BL _print_V4s

  BL    _Invert_SIMD_
  ADRP  X9, _inv@PAGE
  ADD   X9, X9, _inv@PAGEOFF
  ST1   {V2.4s-V5.4s}, [X9]

  .irp off, 0,16,32,48
  ADRP  X9, _inv@PAGE  // reload: printf may clobber X9
  ADD   X9, X9, _inv@PAGEOFF
  LDR   Q2, [X9, #\off]
  BL    _print_V4s_FP
  .endr

  MOV W0,0
  LDP X29, X30, [SP], 32
  RET

.global _Add_SIMD_
  a: .byte 4,2,5,8,6,3,7,1
  b: .byte 9,5,2,3,7,8,4,6
  a_16: .byte 4,2,5,8,6,3,7,1,7,5,2,4,8,3,6,1
  b_16: .byte 9,5,2,3,7,8,4,6,2,5,3,4,9,7,8,6
_Add_SIMD_:
    ADR X0,a_16
    LD1 {V0.16b}, [X0]
    ADR X0,b_16
    LD1 {V1.16b}, [X0]

    ADD V2.16b,V0.16b,V1.16b

    RET

.global _Shift_SIMD_
  s: .byte 3,6,2,4,2,3,1,5
  s_16: .byte 3,6,2,4,2,3,1,5,4,1,2,4,1,5,3,7
_Shift_SIMD_:
    ADR X0,a_16
    LD1 {V0.16b}, [X0]
    ADR X0,s_16
    LD1 {V1.16b}, [X0]

    USHL V2.16b,V0.16b,V1.16b

    RET

.global _Mult_SIMD_
_Mult_SIMD_:
    ADR X0,a_16
    LD1 {V0.16b}, [X0]
    ADR X0,b_16
    LD1 {V1.16b}, [X0]

    MUL V2.16b,V0.16b,V1.16b

    RET

.global _Mean_SIMD_
_Mean_SIMD_:
    ADR X0,a_16
    LD1 {V0.16b}, [X0]

    FMOV H1, 16.0

    UADDLV H2, V0.16b
    UCVTF H2, H2, 4 // Convert to float and shift right 4
    FCVT S2, H2

    RET

.global _Trace_SIMD_
  a_16f: .float 4,2,5,8,6,3,7,1,7,5,2,4,8,3,6,1
_Trace_SIMD_:
  ADR X0,a_16f
  LD1 {V3.4s,V4.4s,V5.4s,V6.4s}, [X0]

  MOV S0, V3.s[0]
  MOV S1, V4.s[1]
  FADD S2, S1, S0
  MOV S0, V5.s[2]
  FADD S2, S2, S0
  MOV S0, V6.s[3]
  FADD S2, S2, S0

  RET

.global _Dot_SIMD_
_Dot_SIMD_:
    ADR X0,a_16
    LD1 {V0.16b}, [X0]
    ADR X0,s_16
    LD1 {V1.16b}, [X0]

    /* Builtin:
      MOVI V3.4s, 0
      UDOT V3.4s,V0.16b,V1.16b
      ADDV S2, V3.4s
    */

    MUL V3.16b,V0.16b,V1.16b
    ADDV B2,V3.16b

    RET

.global _MinMax_SIMD_
_MinMax_SIMD_:
  ADR X0,a_16
  LD1 {V3.16b}, [X0]

  //for larger vectors, loop through and use these and UMAX/UMIN
  //MOV W0, 255
  //DUP V3.8b, W0 //min
  //EOR V4.8b, V4.8b, V4.8b //max

  //these are relatively slow and should only be used at the end
  //still 'parallel' because they compare pairs at once
  //Log2(8) = 3
  UMINV B8, V3.16b
  UMAXV B9, V3.16b

  RET

.global _Cor_SIMD_
_Cor_SIMD_:
  ADR X0, a_16
  LD1  {V0.16b}, [X0] // 16 x values, 8-bit
  ADR X0, b_16
  LD1  {V2.16b}, [X0] // 16 y values, 8-bit

  SADDLV H4, V0.16b
  SMOV   W1, V4.H[0] // sum_x
  SADDLV H4, V2.16b
  SMOV   W2, V4.H[0] // sum_y

  SMULL  V4.8h, V0.8b,  V0.8b
  SMULL2 V5.8h, V0.16b, V0.16b
  SADDLV S4, V4.8h
  SADDLV S5, V5.8h
  ADD    V4.2s, V4.2s, V5.2s
  FMOV   W3, S4 // sum_xx

  SMULL  V5.8h, V2.8b,  V2.8b
  SMULL2 V6.8h, V2.16b, V2.16b
  SADDLV S5, V5.8h
  SADDLV S6, V6.8h
  ADD    V5.2s, V5.2s, V6.2s
  FMOV   W4, S5 // sum_yy

  SMULL  V6.8h, V0.8b,  V2.8b
  SMULL2 V7.8h, V0.16b, V2.16b
  SADDLV S6, V6.8h
  SADDLV S7, V7.8h
  ADD    V6.2s, V6.2s, V7.2s
  FMOV   W5, S6 // sum_xy

  LSL    W6, W5, #4     // 16*sum_xy
  MSUB   W6, W1, W2, W6 //   - sum_x*sum_y (rho numerator)
  LSL    W7, W3, #4     // 16*sum_xx
  MSUB   W7, W1, W1, W7 //   - sum_x^2
  LSL    W8, W4, #4     // 16*sum_yy
  MSUB   W8, W2, W2, W8 //   - sum_y^2

  SCVTF  S0, W6 // rho numerator
  SCVTF  S1, W7
  SCVTF  S3, W8
  FSQRT  S1, S1
  FSQRT  S3, S3
  FMUL   S1, S1, S3  // rho denominator
  FDIV   S2, S0, S1  // rho
  RET

.global _Trans_SIMD_
_Trans_SIMD_:
  ADR X0,a_16
  LD1 {V0.16b}, [X0]

  EXT  V1.16b, V0.16b, V0.16b, #8   // bring high half down
  ZIP1 V2.16b, V0.16b, V1.16b       // interleave halves
  EXT  V1.16b, V2.16b, V2.16b, #8   // low half
  ZIP1 V2.16b, V2.16b, V1.16b       // interleave again = transpose

  RET

.global _MatMul_SIMD_
_MatMul_SIMD_:
    //Could also use UMMLA on higher architectures
    ADR  X9, a_16  // A
    ADR  X10, b_16 // B

    MOV  X12, #0 // i = 0
  matmul_i_loop:
    // A row pointer: A + i*4
    ADD  X13, X9, X12, LSL #3
    // Reset B pointer
    MOV  X14, X10
    // Initialize four SIMD accumulators
    MOVI V3.4S, #0

    MOV  X15, #0        // k = 0
    matmul_k_loop:
      LD1R  {V0.16B}, [X13], #1    // A[i][k] in every byte lane
      //H1 = {B[k][0],B[k][1]}
      LDR   H1, [X14], #2         // B[k][0], B[k][1]
      UXTL  V0.8H, V0.8B          // u8 -> u16
      UXTL  V1.8H, V1.8B          // via zero-extension
      //V3 += V0 * V1
      UMLAL V3.4S, V0.4H, V1.4H   // u32 accumulate (lanes 0,1 used)

      ADD X15, X15, #1
      CMP X15, #8
      B.LT matmul_k_loop

    // V3.4S = { C[i][0], C[i][1], 0, 0 }
    EXT V2.16B, V2.16B, V3.16B, #8

    ADD X12, X12, #1
    CMP X12, #2
    B.LT matmul_i_loop

  RET

.global _Invert_SIMD_
  neg_third: 
    .float -0.333333333 
    .p2align 4
  ident: 
    .single 1.0, 0.0, 0.0, 0.0
    .single 0.0, 1.0, 0.0, 0.0
    .single 0.0, 0.0, 1.0, 0.0
    .single 0.0 ,0.0, 0.0, 1.0
_Invert_SIMD_:
  .macro matadd CA,CB,CC,CD, AA,AB,AC,AD, BA,BB,BC,BD
    FADD \CA\().4s, \BA\().4s, \AA\().4s
    FADD \CB\().4s, \BB\().4s, \AB\().4s
    FADD \CC\().4s, \BC\().4s, \AC\().4s
    FADD \CD\().4s, \BD\().4s, \AD\().4s
  .endm

  .macro matmul CA,CB,CC,CD, AA,AB,AC,AD, BA,BB,BC,BD
    FMUL \CA\().4s, \BA\().4s, \AA\().s[0]
    FMLA \CA\().4s, \BB\().4s, \AA\().s[1]
    FMLA \CA\().4s, \BC\().4s, \AA\().s[2]
    FMLA \CA\().4s, \BD\().4s, \AA\().s[3]

    FMUL \CB\().4s, \BA\().4s, \AB\().s[0]
    FMLA \CB\().4s, \BB\().4s, \AB\().s[1]
    FMLA \CB\().4s, \BC\().4s, \AB\().s[2]
    FMLA \CB\().4s, \BD\().4s, \AB\().s[3]

    FMUL \CC\().4s, \BA\().4s, \AC\().s[0]
    FMLA \CC\().4s, \BB\().4s, \AC\().s[1]
    FMLA \CC\().4s, \BC\().4s, \AC\().s[2]
    FMLA \CC\().4s, \BD\().4s, \AC\().s[3]

    FMUL \CD\().4s, \BA\().4s, \AD\().s[0]
    FMLA \CD\().4s, \BB\().4s, \AD\().s[1]
    FMLA \CD\().4s, \BC\().4s, \AD\().s[2]
    FMLA \CD\().4s, \BD\().4s, \AD\().s[3]
  .endm

  .macro mul_scalar BA,BB,BC,BD, AA,AB,AC,AD, VS
    FMUL \BA\().4s, \AA\().4s, \VS\().s[0]
    FMUL \BB\().4s, \AB\().4s, \VS\().s[0]
    FMUL \BC\().4s, \AC\().4s, \VS\().s[0]
    FMUL \BD\().4s, \AD\().4s, \VS\().s[0]
  .endm
  
  .macro trace S_A, VA, VB, VC, VD, S_B
    MOV \S_A, \VA\().s[0]
    MOV \S_B, \VB\().s[1]
    FADD \S_A, \S_A, \S_B
    MOV \S_B, \VC\().s[2]
    FADD \S_A, \S_A, \S_B
    MOV \S_B, \VD\().s[3]
    FADD \S_A, \S_A, \S_B
  .endm

  ADR X0, a_16f
  LD1 {V0.4s-V3.4s}, [X0]

  trace S28, V0,V1,V2,V3, S27 // S28 = t1

  matmul V4,V5,V6,V7, V0,V1,V2,V3, V0,V1,V2,V3 // m2 = m*m
  trace S29, V4,V5,V6,V7, S27 //S29 = t2

  matmul V16,V17,V18,V19, V4,V5,V6,V7, V0,V1,V2,V3 // m3 = m*m*m
  trace S30, V16,V17,V18,V19, S27 //S30 = t3

  matmul V20,V21,V22,V23, V16,V17,V18,V19, V0,V1,V2,V3 // m4 = m*m*m*m
  trace S31, V20,V21,V22,V23, S27 //S31 = t4

  FNEG S8, S28 // c1 = -t1

  // c2 = -1 / 2 * (c1 * t1 + t2)
  FMUL S24, S8, S28  // c1 * t1
  FADD S24, S24, S29 // c1 * t1 + t2
  FMOV S25, -0.5
  FMUL S9, S25, S24 //c2

  // c3 = -1 / 3 * (c2 * t1 + c1 * t2 + t3)
  FMUL S24, S9, S28  // c2 * t1
  FMUL S25, S8, S29  // c1 * t2
  FADD S25, S25, S30 // c1 * t2 + t3
  FADD S25, S25, S24 // c1 * t2 + t3 + c2 * t1
  LDR S26, neg_third
  FMUL S10, S26, S25 // c3

  // c4 = -1 / 4 * (c3 * t1 + c2 * t2 + c1 * t3 + t4)
  FMUL S24, S10, S28 // c3 * t1
  FMUL S25, S9, S29  // c2 * t2
  FMUL S26, S8, S30  // c1 * t3
  FADD S26, S26, S31 // c1 * t3 + t4
  FADD S27, S24, S25
  FADD S11, S27, S26
  FMOV S25, -0.25
  FMUL S11, S25, S11 //c4

  ADR X4, ident
  LD1 {V24.4s-V27.4s}, [X4]

  mul_scalar V24,V25,V26,V27, V24,V25,V26,V27, V10 // c3 * I
  mul_scalar V0,V1,V2,V3, V0,V1,V2,V3, V9 // c2 * m
  mul_scalar V4,V5,V6,V7, V4,V5,V6,V7, V8 // c1 * m2
  matadd V28,V29,V30,V31, V24,V25,V26,V27, V0,V1,V2,V3 // c3 * I + c2 * m
  matadd V28,V29,V30,V31, V28,V29,V30,V31, V4,V5,V6,V7 // += c1 * m2
  matadd V28,V29,V30,V31, V28,V29,V30,V31, V16,V17,V18,V19 // += m3

  FMOV S6, -1.0
  FDIV S6, S6, S11 // -1 / c4
  mul_scalar V2,V3,V4,V5, V28,V29,V30,V31, V6 // inverse

  RET

.global _Sort_SIMD_
  c_16: .byte 7,3,15,4,37,8,65,2,54,29,38,28,56,69,42,11
_Sort_SIMD_:
  ADR X0,c_16
  LD1 {V0.16b}, [X0] //arr
  EOR V1.16b, V1.16b, V1.16b //rank
  
  MOV W0, 0//i
  rank_loop:
    //fill V4.16b with c_16[i]
    DUP V3.16b, W0
    TBL V4.16b, {V0.16b}, V3.16b

    //store ranks in V1
    CMGT V5.16b, V0.16b, V4.16b
    SUB V1.16b, V1.16b, V5.16b

    ADD W0, W0, 1
    CMP W0, 16
    B.LT rank_loop

  EOR V2.16b, V2.16b, V2.16b
  MOV W0, 0//k
  place_loop:
    //Fill V4 with 1 where rank == k
    DUP V3.16b, W0
    CMEQ V4.16b, V1.16b, V3.16b
    //Store the element that matches K in B5
    AND V4.16b, V4.16b, V0.16b
    UMAXV B5, V4.16b
    //Shift V2 down and append B5
    EXT V2.16b, V2.16b, V5.16b, #1

    ADD W0, W0, 1
    CMP W0, 16
    B.LT place_loop

  RET
