#include <stdio.h>
#include <stdlib.h>
#include <math.h>

#define BLOCK_SIZE 16

__global__
void modify_image_kernel(int*, int*, int, int);
void modify_image(int*, int*, int, int);
void load_image (int**, int*, int*, char*);
void save_image (int*, int, int, char*);

int main(int argc, char** argv){
	int A_rows, A_cols;
	int *A, *B;
	char* filename_input = argv[1];
  char* filename_output = argv[2];
  if (argc < 3) {
    printf("Usage: %s input.pgm output.pgm\n", argv[0]);
    return 1;
  }
	load_image (&A, &A_rows, &A_cols, filename_input);
  B = (int*) calloc(A_rows*A_cols,sizeof(int));
  if (B == NULL) {
    fputs ("Memory error",stderr);
    exit (2);
  }
  modify_image (A, B, A_rows, A_cols);
	save_image (B, A_rows, A_cols, filename_output);
	free(A);
  free(B);
	return 0;
}

__global__
void modify_image_kernel(int* d_A, int* d_B, int height, int width) {
  float value;
  int row = blockIdx.y*blockDim.y + threadIdx.y;
  int col = blockIdx.x*blockDim.x + threadIdx.x;
  if ((row<height) && (col<width)){
    if (d_A[row*width+col]<=10)
      d_B[row*width+col] = 255;
    else{
      value = round(0.1*(float)(d_A[row*width+col]));
      if (value > 255)
        value = 255;
      d_B[row*width+col] =(int) value;
    }
  }
}

void modify_image(int* h_A, int* h_B, int r, int c) {
  int size = r*c*sizeof(int);
  int* d_A, *d_B;
  int nothreadsx = BLOCK_SIZE;
  int nothreadsy = BLOCK_SIZE;
  int noblocksx = ceil((float)c/ (float)nothreadsx);
  int noblocksy = ceil((float)r/ (float)nothreadsy);
  dim3 noblocks(noblocksx,noblocksy,1);
  dim3 nothreads(nothreadsx,nothreadsy,1);
  printf("CUDA ORGANIZATION: %d %d %d %d\n",noblocksx, noblocksy, nothreadsx, nothreadsy );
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
  cudaMemcpy(d_A, h_A, size, cudaMemcpyHostToDevice);
  modify_image_kernel<<< noblocks,nothreads >>>(d_A, d_B, r, c);
  err = cudaGetLastError();
  if (err != cudaSuccess)
    printf("CUDA error: %s\n", cudaGetErrorString(err));
  cudaMemcpy(h_B, d_B, size, cudaMemcpyDeviceToHost);
  cudaFree(d_A);
  cudaFree(d_B);
}

void load_image (int** A, int* r, int* c, char* filename){
  int i, j, index, rows, cols, maxvalue, data;
  FILE *fp;
  char ascii[2];
  unsigned long nBytes;
  fp = fopen(filename, "r");
  if(fp == NULL) {
    printf("File can't be opened\n");
    exit(1);
  }
  else {
    fscanf (fp, "%s", ascii);
    printf ("%s\n",ascii);
    fscanf (fp, "%d", &cols);
    printf ("%d\n",cols);
    fscanf (fp, "%d", &rows);
    printf ("%d\n",rows);
    fscanf (fp, "%d", &maxvalue);
    printf ("%d\n",maxvalue);    
    nBytes = rows*cols*sizeof(int);
    *A = (int*) malloc(nBytes);
    if (*A == NULL) {
      fputs ("Memory error",stderr);
      exit (2);
    }
    for (i=0; i<rows; i++)
      for (j=0;j<cols;j++){
        fscanf (fp, "%d", &data);
        index=j+i*cols;
        (*A)[index]=data;
      }
    *c = cols;
    *r = rows;
    fclose(fp);
  }
}

void save_image (int* A, int r, int c, char* filename){
  int i, j;
  FILE *fp;
  fp = fopen(filename, "w");
  if(fp == NULL) {
    printf("File can't be opened\n");
    exit(1);
  }
  else {
    fprintf(fp, "P2\n%d %d\n255\n",c , r);
    for (i=0;i<r;i++)
      for (j=0;j<c;j++)
        fprintf(fp, "%d\n",A[i*c+j]);
    fclose(fp);
  }
}