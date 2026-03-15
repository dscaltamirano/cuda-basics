# CUDA Hello World (1D Grid)

This example demonstrates a basic CUDA kernel launch using
a one-dimensional grid and block configuration.

Each thread prints its:
- local thread index (threadIdx.x)
- block index (blockIdx.x)
- block size (blockDim.x)
- grid size (gridDim.x)

This program illustrates how CUDA organizes threads in a
1D execution model, which is commonly used for vector-based
problems.


## Compile
nvcc hello.cu -o hello

## Run
./hello
