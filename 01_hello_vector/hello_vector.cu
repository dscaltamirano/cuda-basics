#include <stdio.h>
__global__ void hello( void) {
  printf("GPU: thread %d/%d and block %d/%d\n",
         threadIdx.x, blockDim.x, blockIdx.x, gridDim.x);
} 
int main( void) {
  printf( "Hello Cuda!\n" );
  long int NUM_BLOCKS = 4; //2147483647;
  long int BLOCK_WIDTH = 8; //1024;
  hello<<<NUM_BLOCKS, BLOCK_WIDTH>>>();
  cudaDeviceSynchronize();
  printf( "Welcome back to CPU!\n" );
  return (0);
}