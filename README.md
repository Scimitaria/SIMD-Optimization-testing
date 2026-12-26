# SIMD-Optimization-testing
Comparing runtimes between regular and SIMD ARM64 operations

### Results

Time in nanoseconds

| Prog   |  C++  |  ASM  |  SIMD |
| :---   |  ---: |  ---: |  ---: |
Trace:  |   9.2 |   3.8 |   1.6
Add:    |  21.4 |   7.5 |   1.6
Shift:  |  21.6 |   7.5 |   1.6
Mult:   |  21.4 |   7.5 |   1.6
Mean:   |  62.4 |   7.5 |   1.6
Dot:    |  21.6 |   7.5 |   1.6
Trans:  |  29.9 |   9.4 |   1.6
MinMax: |  35.8 |  18.3 |   1.6
Cor:    |  91.3 |  11.9 |   3.1
MatMul: |  91.7 |  47.0 |   8.1
Invert: | 364.3 | 125.2 |  11.5
Sort:   | 455.2 | 184.0 |  14.6

## What is SIMD?

SIMD (Single Instruction, Multiple Data) is a form of single-core parallel processing in assembly.
Basically, a large register can pretend to be a bunch of small registers in a trench coat, eg:  
```asm
V0 (128 bits), represented as V0.16b (16 1-byte registers):
|==|==|==|==|==|==|==|==|==|==|==|==|==|==|==|==|
```

These registers can then be manipulated with instructions, effectively applying them to an 'array' in parallel.  

Interestingly, the initialization overhead is reversed here. In normal programming, the cost of spawning threads cuts into the optimization of parallelization. In SIMD, you're simply manipulating a register. A comparable program in standard assembly would require reading from and writing to stack memory, which takes longer. So SIMD optimization is actually far more effective than high level parallel processing, and as a bonus, it's often easier to write!


### A brief note on optimization flags

As the various C++ benchmarks don't do anything with their computed values, optimization flags such as -O2 will simply ignore them and collect a 0.0 ns time!
To remedy this, I added a bunch of preprocessor macros which detect the presence of optimization and trivially 'use' the computed values to force evaluation.
