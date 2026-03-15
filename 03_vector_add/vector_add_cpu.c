#include <stdlib.h>
#include <stdio.h>
#include <math.h>
#include <time.h>

void vecAdd(float* h_A, float* h_B, float* h_C, int n) {
  int i;
  for (i = 0; i < n; i++)
    h_C[i] = h_A[i] + h_B[i];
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

/*
  for ( i = 0 ; i < N ; i++)
      printf("  %5.2f ", h_A[i] );
  printf("\n") ;
  for ( i = 0 ; i < N ; i++)
      printf("  %5.2f ", h_B[i] );
  printf("\n") ;
  for ( i = 0 ; i < N ; i++)
      printf("  %5.2f ", h_C[i] );
  printf("\n") ;
*/
  free(h_A);
  free(h_B);
  free(h_C);
  printf("It took %ld ticks (%f seconds).\n",
         (long)(tf - t0),
         (double)(tf - t0) / CLOCKS_PER_SEC);

  return 0;
}