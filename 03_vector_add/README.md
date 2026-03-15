# Vector Addition (CPU vs CUDA)

This example implements vector addition on both CPU and GPU to illustrate basic parallel programming concepts and performance comparison.

## Description
- CPU version uses a simple sequential loop.
- CUDA version uses a 1D grid of threads and global memory.

The CUDA implementation demonstrates:
- Host ↔ Device memory transfers
- Kernel launch configuration
- Thread indexing
- Basic GPU parallelism

## Files
- vector_add_cpu.c — CPU implementation (baseline)
- vector_add.cu — CUDA implementation

## Requirements
- GCC
- NVIDIA GPU with CUDA support
- CUDA Toolkit

## Compile

CPU version:
gcc vector_add_cpu.c -lm -o vector_add_cpu

CUDA version:
nvcc vector_add.cu -o vector_add

## Run
./vector_add_cpu
./vector_add

## Notes
The reported execution time for the CUDA version corresponds to the total execution time, including memory allocation and data transfers between host and device.
