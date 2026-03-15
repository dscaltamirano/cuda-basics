# Matrix Multiplication (Tiled CUDA)

Optimized matrix multiplication using shared memory tiling.

Each block loads tiles of the input matrices into shared memory to reduce global memory accesses.

## Description
- 2D grid and 2D blocks
- Shared memory tiling
- One thread computes one output element

## Compile
nvcc matrix_mul_tiled.cu -o matrix_mul_tiled

## Run
./matrix_mul_tiled
