#include <stdio.h>
#include <stdlib.h>
#include <math.h>
#define N 4
__global__ void multiply_kernel(double*, double*, double*);
void multiply(double*, double*, double*);
void print_matrix (double*);
int main(int argc, char** argv){
	double *A, *B, *C;
  unsigned long nBytes = N*N * sizeof(double);
  A = (double *)malloc(nBytes);
  B = (double *)malloc(nBytes);
  C = (double *)malloc(nBytes);
  for (int i=0; i<N; i++)
    for(int j=0; j<N; j++){
      A[j+i*N] = rand()%100;
      B[j+i*N] = rand()%100;
    }
  multiply (A, B, C);
  cudaDeviceSynchronize();
  print_matrix(A);
  print_matrix(B);
  print_matrix(C);
	free(A);
  free(B);
  free(C);
	return 0;
}
void multiply(double* h_A, double* h_B, double* h_C) {
  int size = N*N * sizeof(double);
  double* d_A, *d_B, *d_C;
  int nothreadsx = 16;
  int nothreadsy = 16;
  int noblocksx = ceil((float)N/ (float)nothreadsx);
  int noblocksy = ceil((float)N/ (float)nothreadsy);
  dim3 noblocks(noblocksx,noblocksy,1);
  dim3 nothreads(nothreadsx,nothreadsy,1);
  printf("CUDA ORGANIZATION: %d %d %d %d\n",noblocksx, noblocksy, nothreadsx, nothreadsy );
  printf("MATRIX SIZE: %d %d \n", N, N);
  printf("DEVICE MEMORY REQUIRED: %lu bytes\n", (unsigned long)size);
  cudaError_t err;
  err = cudaMalloc((void**)&d_A, size);
  if (err!= cudaSuccess){
    printf("%s en %s en linea %d\n",cudaGetErrorString(err), __FILE__, __LINE__ );
    exit(EXIT_FAILURE);
  }
  err = cudaMalloc((void**)&d_B, size);
  if (err!= cudaSuccess){
    printf("%s en %s en linea %d\n",cudaGetErrorString(err), __FILE__, __LINE__ );
    exit(EXIT_FAILURE);
  }
  err = cudaMalloc((void**)&d_C, size);
  if (err!= cudaSuccess){
    printf("%s en %s en linea %d\n",cudaGetErrorString(err), __FILE__, __LINE__ );
    exit(EXIT_FAILURE);
  }
  cudaMemcpy(d_A, h_A, size, cudaMemcpyHostToDevice);
  cudaMemcpy(d_B, h_B, size, cudaMemcpyHostToDevice);
  multiply_kernel<<< noblocks,nothreads >>>(d_A, d_B, d_C);
  cudaDeviceSynchronize();
  cudaMemcpy(h_C, d_C, size, cudaMemcpyDeviceToHost);
  cudaFree(d_A);
  cudaFree(d_B);
  cudaFree(d_C);
}
__global__ void multiply_kernel(double* d_A, double* d_B, double* d_C) {
  double value;
  int row = blockIdx.y*blockDim.y + threadIdx.y;
  int col = blockIdx.x*blockDim.x + threadIdx.x;
  if ((row<N) && (col<N)){
    value=0;
    for (int k=0; k<N; k++){
      value+=d_A[row*N+k]*d_B[k*N+col];
    }
    d_C[row*N+col] = value;
  }
}
void print_matrix(double* A){
  for (int i=0; i<N; i++){
    for (int j=0; j<N; j++) 
      printf("%5.2f ", A[j+i*N] );
    printf("\n") ;
  }
  printf("\n") ;
}