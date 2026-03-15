# Image Processing with CUDA (PGM)

This example demonstrates a simple image processing operation implemented
using CUDA on a grayscale PGM image.

The program applies an intensity scaling operation to each pixel using a
2D CUDA grid, supporting images of arbitrary size through proper boundary checks.

## Description

Each pixel is processed independently on the GPU using a 2D grid and block configuration. The kernel safely handles image dimensions that are not multiples of the block size.

This example illustrates:
- CUDA 2D grid and block indexing
- Memory transfer between host and device
- Boundary checking for arbitrary image sizes
- Basic image I/O using the PGM (P2) format

## Compile

```bash
nvcc image_scale_cuda.cu -o image_scale_cuda
