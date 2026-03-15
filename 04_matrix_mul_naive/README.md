# Matrix Multiplication (Naive CUDA)

Naive implementation of square matrix multiplication using CUDA.

Each thread computes one element of the output matrix using
global memory only.

## Description
- 2D grid and 2D blocks
- One thread per matrix element
- No shared memory (baseline implementation)

This example serves as a reference for later optimization
using tiling and shared memory.

## Compile
nvcc matrix_mul.cu -o matrix_mul

## Run
./matrix_mul
