#include <stdio.h>
#include <cuda_runtime.h>
int main( void) {
  printf( "Hello Cuda!\n" );
  int dev_count;
  cudaGetDeviceCount (&dev_count);
  printf( "Number of devices: %d\n", dev_count);
  cudaDeviceProp dev_prop;
  for (int i=0; i<dev_count; i++) {
    cudaGetDeviceProperties( &dev_prop, i);
    printf("Device %d: %s\n", i, dev_prop.name);
  }
  printf( "maxThreadsPerBlock:%d\n", dev_prop.maxThreadsPerBlock);
  printf( "multiProcessorCount: %d\n", dev_prop.multiProcessorCount); //number of SM
  printf( "clockRate %d KHz\n", dev_prop.clockRate);
  printf( "maxThreadsDim.x: %d\n", dev_prop.maxThreadsDim[0]);
  printf( "maxThreadsDim.y: %d\n", dev_prop.maxThreadsDim[1]);
  printf( "maxThreadsDim.z: %d\n", dev_prop.maxThreadsDim[2]);
  printf( "maxGridSize.x: %d\n", dev_prop.maxGridSize[0]);
  printf( "maxGridSize.y: %d\n", dev_prop.maxGridSize[1]);
  printf( "maxGridSize.z: %d\n", dev_prop.maxGridSize[2]);
  printf( "warpSize: %d\n", dev_prop.warpSize);
  return (0);
}