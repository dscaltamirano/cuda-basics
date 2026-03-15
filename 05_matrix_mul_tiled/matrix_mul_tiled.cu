#include <stdio.h>
#include <stdlib.h>
#include <math.h>
#include <time.h>
#define NTHREADS 2 //16 //TILE_WIDTH
#define N 6 //8192 // Multiplos de NTHREADS
__global__ void multiply_kernel(double*, double*, double*);
void multiply(double*, double*, double*);
void print_matrix (double*);
int main(int argc, char** argv){
	double *A, *B, *C;
  unsigned long nBytes = N*N*sizeof(double);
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
  long size = N*N * sizeof(double);
  double* d_A, *d_B, *d_C;
  int noblocksxy = ceil((float)N/ (float)NTHREADS);
  dim3 noblocks(noblocksxy,noblocksxy,1);
  dim3 nothreads(NTHREADS,NTHREADS,1);
  int dev_count;
  cudaGetDeviceCount (&dev_count);
  cudaDeviceProp dev_prop;
  for (int i=0; i<dev_count; i++)
    cudaGetDeviceProperties( &dev_prop, i);
  printf("CUDA ORGANIZATION: %d %d %d %d\n",
         noblocksxy, noblocksxy, NTHREADS, NTHREADS );
  printf("MATRIX SIZE: %d %d \n", N, N);
  printf("DEVICE MEMORY REQUIRED (GLOBAL): %d bytes of %d bytes\n",
         3*size, dev_prop.totalGlobalMem);
  printf("DEVICE MEMORY REQUIRED (SHARED): %d bytes of %d bytes\n",
         3*NTHREADS*NTHREADS*sizeof(double), dev_prop.sharedMemPerBlock);
  printf("DEVICE MEMORY REQUIRED (REGS): %d bytes of %d bytes\n",
         (11*sizeof(int))+sizeof(double), dev_prop.regsPerBlock);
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
  __shared__ double Ads[NTHREADS][NTHREADS];
  __shared__ double Bds[NTHREADS][NTHREADS];
  int tx = threadIdx.x;
  int ty = threadIdx.y;
  int bx = blockIdx.x;
  int by = blockIdx.y;
  int row = by*NTHREADS + ty;
  int col = bx*NTHREADS + tx;
  int notiles = (int) ceil((float)N/(float)NTHREADS);
  int indexA, indexB;
  double value = 0.0;
  // Ciclo para recorrer mozaicos.
  for (int m=0; m<notiles; m++){
    // row*N posiciona en la fila donde inicia el mozaico
    // m*TILE_WIDTH posiciona en la columna donde inicia el mozaico
    // tx posiciona en columna dentro del mosaico
    indexA=(row*N)+(m*NTHREADS)+tx;
    // m*TILE_WIDTH*N posiciona en la fila donde inicia el mozaico
    // ty*N posiciona en la fila dentro del mozaico
    // col posiciona en columna dentro del mosaico
    indexB=(m*NTHREADS+ty)*N+col;
    // Cargar colaborativamente la memoria.
    if (row < N && (m*NTHREADS + tx) < N)
        Ads[ty][tx] = d_A[indexA];
    else
    Ads[ty][tx] = 0.0;
    if ((m*NTHREADS + ty) < N && col < N)
        Bds[ty][tx] = d_B[indexB];
    else
        Bds[ty][tx] = 0.0;
    __syncthreads();
    // Calcular producto punto parcial
    for (int k=0; k<NTHREADS; k++){
      value+=Ads[ty][k]*Bds[k][tx];
    }
    __syncthreads();
  } // enf for m...notiles
  if (row < N && col < N)
    d_C[row*N+col] = value;

} //end multiply_kernel
void print_matrix(double* A){
  for (int i=0; i<N; i++){
    for (int j=0; j<N; j++) 
      printf("%5.2f ", A[j+i*N] );
    printf("\n") ;
  }
  printf("\n") ;
}