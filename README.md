# SIMD-Optimization-testing
Comparing runtimes between regular and SIMD ARM64 operations

## What is SIMD?

SIMD (Single Instruction, Multiple Data) is a form of single-core parallel processing in assembly.
Basically, a large register can pretend to be a bunch of small registers in a trench coat, eg:  
```asm
//V0 (128 bits), represented as V0.16b (16 1-byte registers):
|==|==|==|==|==|==|==|==|==|==|==|==|==|==|==|==|
```

These registers can then be manipulated with instructions, effectively applying them to an 'array' in parallel.  

Interestingly, the initialization overhead is reversed here. In normal programming, the cost of spawning threads cuts into the optimization of parallelization. In SIMD, you're simply manipulating a register. A comparable program in standard assembly would require reading from and writing to stack memory, which takes longer. So SIMD optimization is actually far more effective than high level parallel processing, and as a bonus, it's often easier to write!


### A brief note on optimization flags

As the various C++ benchmarks don't do anything with their computed values, optimization flags such as -O2 will simply ignore them and collect a 0.0 ns time!
To remedy this, I added a bunch of preprocessor macros which detect the presence of optimization and trivially 'use' the computed values to force evaluation.
