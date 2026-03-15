# CUDA Hello World (3D Grid)

Basic CUDA hello world example using a 3D grid and 3D blocks.

This program prints:
- thread indices: (x, y, z)
- block indices: (x, y, z)
- block dimensions
- grid dimensions

It illustrates how CUDA organizes threads in three dimensions,
which is commonly used for volumetric data and 3D simulations.

## Compile
nvcc hello_3d.cu -o hello_3d

## Run
./hello_3d
