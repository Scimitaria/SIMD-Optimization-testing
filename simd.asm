.align 4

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

  BL _Dot_SIMD_
  BL _print_B2

  BL _MinMax_SIMD_
  MOV V2.b[0], V8.b[0]
  BL _print_B2
  MOV V2.b[0], V9.b[0]
  BL _print_B2

  BL _Sort_SIMD_
  BL _print_V16b

  BL _MatMul_SIMD_
  BL _print_V4s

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

.global _Dot_SIMD_
_Dot_SIMD_:
    ADR X0,a_16
    LD1 {V0.16b}, [X0]
    ADR X0,s_16
    LD1 {V1.16b}, [X0]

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

.global _MatMul_SIMD_
_MatMul_SIMD_:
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
