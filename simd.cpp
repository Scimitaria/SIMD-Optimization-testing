#include <iostream>
#include <sstream>
#include <iomanip>
#include <random>
#include <chrono>
using namespace std;

/*TODO:
    can use 3rd-party libraries to benchmark cycle count:
    using EvalFn = double (*)(Func);
    EvalFn eval = true ? static_cast<EvalFn>(cycles) : static_cast<EvalFn>(time);

    can shortcut ifdef by eliminating the -O2 component flag that flattens void functions
*/
#ifdef __OPTIMIZE__
    std::stringstream ss;
#endif


template <typename Func>
double time(Func func){
    using nanoseconds = std::chrono::time_point<std::chrono::steady_clock>;
    using clk = std::chrono::steady_clock;
    constexpr int N = 10'000'000;
    func(); //warmup
    nanoseconds t0 = clk::now();
    for(int i=0;i<N;i++) func();
    nanoseconds t1 = clk::now();
    return std::chrono::duration<double, std::nano>(t1-t0).count() / N;
}

template <typename Func>
void compare(Func cpp, Func assembly, Func simd){
    printf(" %5.1f | %5.1f | %5.1f\n", time(cpp), time(assembly), time(simd));
}

//C++ and ASM are O(N)
//SIMD is O(1)
void add(){
    int a[16] = {4,2,5,8,6,3,7,1,7,5,2,4,8,3,6,1};
    int b[16] = {9,5,2,3,7,8,4,6,2,5,3,4,9,7,8,6};
    int c[16];
    for(int i=0;i<16;i++) c[i]=a[i]+b[i];

    #ifdef __OPTIMIZE__
        ss << c;
    #endif
}
extern "C" void Add_ASM_();
extern "C" void Add_SIMD_();

//C++ and ASM are O(N)
//SIMD is O(1)
void shift(){
    int a[16] = {4,2,5,8,6,3,7,1,7,5,2,4,8,3,6,1};
    int b[16] = {3,6,2,4,2,3,1,5,4,1,2,4,1,5,3,7};
    int c[16];
    for(int i=0;i<16;i++) c[i]=a[i]<<b[i];

    #ifdef __OPTIMIZE__
        ss << c;
    #endif
}
extern "C" void Shift_ASM_();
extern "C" void Shift_SIMD_();

//C++ and ASM are O(N)
//SIMD is O(1)
void mult(){
    int a[16] = {4,2,5,8,6,3,7,1,7,5,2,4,8,3,6,1};
    int b[16] = {9,5,2,3,7,8,4,6,2,5,3,4,9,7,8,6};
    int c[16];
    for(int i=0;i<16;i++) c[i]=a[i]*b[i];

    #ifdef __OPTIMIZE__
        ss << c;
    #endif
}
extern "C" void Mult_ASM_();
extern "C" void Mult_SIMD_();

//C++ and ASM are O(N)
//SIMD is O(1)
void mean(){
    double a[16] = {4,2,5,8,6,3,7,1,7,5,2,4,8,3,6,1};
    double mean = 0.0;

    for(int i=0;i<16;i++) mean+=a[i];
    mean/=16.0;

    #ifdef __OPTIMIZE__
        ss << mean;
    #endif
}
extern "C" void Mean_ASM_();
extern "C" void Mean_SIMD_();

//C++ and ASM are O(N)
//SIMD is O(1)
void dot(){
    int a[16] = {4,2,5,8,6,3,7,1,7,5,2,4,8,3,6,1};
    int b[16] = {3,6,2,4,2,3,1,5,4,1,2,4,1,5,3,7};
    //int c = std::inner_product(a.begin(), a.end(), b.begin(), 0.0);
    int c = 0;
    for(int i=0;i<16;i++) c+=a[i]*b[i];

    #ifdef __OPTIMIZE__
        ss << c;
    #endif
}
extern "C" void Dot_ASM_();
extern "C" void Dot_SIMD_();

//C++, ASM are O(N/r)
//SIMD is O(N/r)
void trace(){
    int A[16] = {
        4,2,5,8,
        6,3,7,1,
        7,5,2,4,
        8,3,6,1
    };

    int trace = 0;

    for(int i = 0; i < 4; ++i) trace+=A[i+4*i];

    #ifdef __OPTIMIZE__
        ss << trace;
    #endif
}
extern "C" void Trace_ASM_();
extern "C" void Trace_SIMD_();

//C++ and ASM are O(N)
//SIMD is O(Log(N))
void minmax(){
    int a[16] = {4,2,5,8,6,3,7,1,7,5,2,4,8,3,6,1};
    int in=255, ax=0;
    int e;
    for(int i=0;i<16;i++){
        e=a[i];
        if(e<in) in=e;
        if(e>ax) ax=e;
    }

    #ifdef __OPTIMIZE__
        ss << in << ax;
    #endif
}
extern "C" void MinMax_ASM_();
extern "C" void MinMax_SIMD_();

//C++ and ASM are O(N)
//SIMD is O(N)
void cor(){
    double x[16] = {4,2,5,8,6,3,7,1,7,5,2,4,8,3,6,1};
    double y[16] = {9,5,2,3,7,8,4,6,2,5,3,4,9,7,8,6};

    float sum_x=0, sum_y=0, sum_xx=0, sum_yy=0, sum_xy=0;

    for(int i=0; i<16; i++){
        sum_x+=x[i];
        sum_y+=y[i];
        sum_xx+=x[i]*x[i];
        sum_yy+=y[i]*y[i];
        sum_xy+=x[i]*y[i];
    }

    float rho = (16*sum_xy - sum_x*sum_y) / (sqrt(16*sum_xx - sum_x*sum_x) * sqrt(16*sum_yy - sum_y*sum_y));

    #ifdef __OPTIMIZE__
        ss << rho;
    #endif
}
extern "C" void Cor_ASM_();
extern "C" void Cor_SIMD_();

//C++ and ASM are O(N^2)
//SIMD is also O(N^2)
void transpose(){
    int A[16] = {
        4,2,5,8,
        6,3,7,1,
        7,5,2,4,
        8,3,6,1};
    int B[16];

    for(int i=0; i<4; i++) for(int j=0; j<4; j++) B[i*4 + j] = A[j*4 + i];


    /*for(int i=0;i<16;i++){
        if(i>0&&i%4==0) cout << '\n';
        cout << B[i] << " ";
    } cout << '\n';*/
    #ifdef __OPTIMIZE__
        ss << B[0];
    #endif
}
extern "C" void Trans_ASM_();
extern "C" void Trans_SIMD_();

//C++ and ASM are O(N^3)
//Linear flattening optimizes caching and pointers, not time complexity
//Note that N here is smaller than in the previous functions
//SIMD is also O(N^3), but divided by block size
void matmul_slow(){
    using Matrix = std::vector<std::vector<int>>;
    Matrix A = {
        {4,2,5,8,6,3,7,1},
        {7,5,2,4,8,3,6,1}
    };
    Matrix B = {{9,5},{2,3}, {7,8},{4,6},{2,5},{3,4},{9,7},{8,6}};

    int r1 = A.size();
    int c1 = A[0].size();
    int r2 = B.size();
    int c2 = B[0].size();

    if (c1 != r2) throw std::invalid_argument("Matrix dimensions are incompatible for multiplication.");

    Matrix C(r1, std::vector<int>(c2, 0));

    for (int i = 0; i < r1; ++i) {
        for (int j = 0; j < c2; ++j) {
            for (int k = 0; k < c1; ++k) {/*
                cout << "C[" << i << "][" << j << "] += ";
                cout << "A[" << i << "][" << k << "] * ";
                cout << "B[" << k << "][" << j << "]\n";*/
                C[i][j] += A[i][k] * B[k][j];
            }
        }
    }
    /*
    for (const auto& row : C) {
        for (int val : row) std::cout << val << " ";
        std::cout << "\n";
    }*/
    #ifdef __OPTIMIZE__
        ss << C[0][0];
    #endif
}
void matmul(){
    int A[16] = {4,2,5,8,6,3,7,1,7,5,2,4,8,3,6,1};
    int B[16] = {9,5,2,3,7,8,4,6,2,5,3,4,9,7,8,6};

    int r1 = 2;
    int c1 = 8;
    int r2 = 8;
    int c2 = 2;

    //C[c2*r1]
    int C[4] = {};

    for (int i = 0; i < r1; ++i) {
        for (int k = 0; k < c1; ++k) {
            int temp = A[i * c1 + k];
            for (int j = 0; j < c2; ++j) {/*
                cout << "C[" << i*c2+j << "] += ";
                cout << "A[" << i*c1+k << "] * ";
                cout << "B[" << k*c2+j << "]\n";*/
                C[i * c2 + j] += temp * B[k * c2 + j];
            }
        }
    }
    /*
    for(int i=0;i<(c2*r1);i++){
        if(i>0&&i%c2==0) cout << '\n';
        cout << C[i] << " ";
    } cout << '\n';*/
    #ifdef __OPTIMIZE__
        ss << C[0];
    #endif
}
extern "C" void MatMul_ASM_();
extern "C" void MatMul_SIMD_();

//C++ and ASM are O(N^3)
//SIMD is also O(N^3), but divided by block size
void invert(){
    int A[16] = {4,2,5,8,6,3,7,1,7,5,2,4,8,3,6,1};
    double aug[32] = {};
    double B[16];

    int n = 4, w = 2*n;

    for (int i = 0; i < n; ++i) {
        for (int j = 0; j < n; ++j) aug[i*w + j] = A[i*n + j];
        aug[i*w + n + i] = 1.0;
    }

    for (int i = 0; i < n; ++i) {
        // Partial pivoting
        int pivot = i;
        for (int r = i + 1; r < n; ++r)
            if (fabs(aug[r*w + i]) > fabs(aug[pivot*w + i])) pivot = r;

        // swap the whole row
        if (pivot != i) swap_ranges(aug + i*w, aug + (i+1)*w, aug + pivot*w);

        // Scale the pivot row
        double div = aug[i*w + i];
        for (int j = 0; j < w; ++j) aug[i*w + j] /= div;

        // Eliminate the column from the other rows
        for (int r = 0; r < n; ++r) {
            if (r == i) continue;
            double factor = aug[r*w + i];
            for (int j = 0; j < w; ++j) aug[r*w + j] -= factor * aug[i*w + j];
        }
    }

    // Right half is the inverse
    for (int i = 0; i < n; ++i)
        for (int j = 0; j < n; ++j) B[i*n + j] = aug[i*w + n + j];

    /*for(int i=0;i<(16);i++){
        if(i>0&&i%n==0) cout << '\n';
        printf(" %1.3f ", B[i]);
    } cout << '\n';*/
    #ifdef __OPTIMIZE__
        ss << B[0];
    #endif
}
extern "C" void Invert_ASM_();
extern "C" void Invert_SIMD_();

//C++ and ASM are O(N^2)
//SIMD is O(N) but with reduces constant factor via FMA
void sort(){
    int a[16] = {7,3,15,4,37,8,65,2,54,29,38,28,56,69,42,11};
    int ret[16];

    int e1,rank;
    for(int i=0;i<16;i++){
        rank=0;
        e1=a[i];
        for(int j=0;j<16;j++) if(e1>a[j]) rank++;
        ret[rank]=e1;
    }

    #ifdef __OPTIMIZE__
        ss << ret[0];
    #endif
}
extern "C" void Sort_ASM_();
extern "C" void Sort_SIMD_();

int main(){
    cout << " Prog   |  C++  |  ASM  |  SIMD\n";
    cout << "-------------------------------\n";

    cout << "Trace:  |";
    compare(trace,Trace_ASM_,Trace_SIMD_);
    cout << "Add:    |";
    compare(add,Add_ASM_,Add_SIMD_);
    cout << "Shift:  |";
    compare(shift,Shift_ASM_,Shift_SIMD_);
    cout << "Mult:   |";
    compare(mult,Mult_ASM_,Mult_SIMD_);
    cout << "Mean:   |";
    compare(mean,Mean_ASM_,Mean_SIMD_);
    cout << "Dot:    |";
    compare(dot,Dot_ASM_,Dot_SIMD_);
    cout << "Trans:  |";
    compare(transpose,Trans_ASM_,Trans_SIMD_);
    cout << "MinMax: |";
    compare(minmax,MinMax_ASM_,MinMax_SIMD_);
    cout << "Cor:    |";
    compare(cor,Cor_ASM_,Cor_SIMD_);
    cout << "MatMul: |";
    compare(matmul,MatMul_ASM_,MatMul_SIMD_);
    cout << "Invert: |";
    compare(invert,Invert_ASM_,Invert_SIMD_);
    cout << "Sort:   |";
    compare(sort,Sort_ASM_,Sort_SIMD_);

    #ifdef __OPTIMIZE__
        auto str = ss.str();
        volatile char sink = str[0]; // Forces buffer creation
        (void)sink;
    #endif
    return 0;
}
