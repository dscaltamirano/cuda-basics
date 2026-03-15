#include <stdio.h>
__global__ void hello( void) {
  printf("GPU: thread %d %d %d/%d %d %d and block %d %d %d/%d %d %d\n",
         threadIdx.x, threadIdx.y, threadIdx.z,
   blockDim.x, blockDim.y, blockDim.z,
   blockIdx.x, blockIdx.y, blockIdx.z,
   gridDim.x, gridDim.y, gridDim.z);
} 
int main( void) {
  printf( "Hello Cuda!\n" );
  dim3 NUM_BLOCKS (2,3,4); //2147483647;
  dim3 BLOCK_WIDTH (2,4,6); //1024;
  hello<<<NUM_BLOCKS, BLOCK_WIDTH>>>();
  cudaDeviceSynchronize();
  printf( "Welcome back to CPU!\n" );
  return (0);
}