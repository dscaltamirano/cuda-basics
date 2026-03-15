#include <stdlib.h>
#include <stdio.h>
#include <math.h>
#include <time.h>

__global__
void vecAddKernel(float* d_A, float*d_B, float* d_C, int n){
  int i= threadIdx.x + blockDim.x*blockIdx.x;
  if (i<n)
    d_C[i] = d_A[i] + d_B[i];
}

void vecAdd(float* h_A, float* h_B, float* h_C, int n) {
  int size = n*sizeof(float);
  float* d_A, *d_B, *d_C;
  cudaError_t err;
  err = cudaMalloc((void**)&d_A, size);
  if (err!= cudaSuccess){
    printf("%s en %s en linea %d\n",cudaGetErrorString(err),
            __FILE__, __LINE__ );
    exit(EXIT_FAILURE);
  }
  err = cudaMalloc((void**)&d_B, size);
  if (err!= cudaSuccess){
    printf("%s en %s en linea %d\n",cudaGetErrorString(err),
            __FILE__, __LINE__ );
    exit(EXIT_FAILURE);
  }
  err = cudaMalloc((void**)&d_C, size);
  if (err!= cudaSuccess){
    printf("%s en %s en linea %d\n",cudaGetErrorString(err),
            __FILE__, __LINE__ );
    exit(EXIT_FAILURE);
  }

  cudaMemcpy(d_A, h_A, size, cudaMemcpyHostToDevice);
  cudaMemcpy(d_B, h_B, size, cudaMemcpyHostToDevice);

  vecAddKernel<<< ceil(n/256.0),256>>>(d_A, d_B, d_C, n);
  cudaError_t kernelErr = cudaGetLastError();
  if (kernelErr != cudaSuccess)
    printf("Kernel error: %s\n", cudaGetErrorString(kernelErr));
  cudaDeviceSynchronize();

  cudaMemcpy(h_C, d_C, size, cudaMemcpyDeviceToHost);
  cudaFree(d_A);
  cudaFree(d_B);
  cudaFree(d_C);
}

int main() {
  clock_t t0, tf;
  int N=250000000;
  int i;
  float *h_A, *h_B, *h_C ;
  unsigned long nBytes = N* sizeof(float);
  h_A = (float *)malloc(nBytes);
  h_B = (float *)malloc(nBytes);
  h_C = (float *)malloc(nBytes);
  for ( i = 0 ; i < N ; i++) { 
      h_A[i] = sin((float)i);
      h_B[i] = cos((float)i);
  }
  t0 = clock();
  vecAdd(h_A, h_B, h_C, N);
  tf = clock();

  // for ( i = 0 ; i < N ; i++)
  //     printf("  %5.2f ", h_A[i] );
  // printf("\n") ;
  // for ( i = 0 ; i < N ; i++)
  //     printf("  %5.2f ", h_B[i] );
  // printf("\n") ;
  // for ( i = 0 ; i < N ; i++)
  //     printf("  %5.2f ", h_C[i] );
  // printf("\n") ;

  free(h_A);
  free(h_B);
  free(h_C);
  printf ("It took me %d clicks (%f seconds).\n", tf-t0,
	  ((float)(tf-t0)/CLOCKS_PER_SEC));

  return 0;
}