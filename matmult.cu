
#include "utils.h"
#include <cstdio>
#include <cstdlib>
#include <functional>
#include <iostream>

// Assuming p/2 processors -> n^2logn

void profileCudaKernel(const std::string &label,
                       std::function<void()> kernelLaunch) {
  cudaEvent_t start, stop;
  cudaEventCreate(&start);
  cudaEventCreate(&stop);
  cudaEventRecord(start);

  kernelLaunch(); // Kernel launch happens here

  cudaEventRecord(stop);
  cudaEventSynchronize(stop);

  float ms = 0;
  cudaEventElapsedTime(&ms, start, stop);
  std::cout << label << " took " << ms << " ms" << std::endl;

  cudaEventDestroy(start);
  cudaEventDestroy(stop);
}
// Kernel function to add the elements of two arrays
__global__ void chunkedAdd(int n, int *mat1, int *mat2, int *out) {
  int index = threadIdx.x;
  int threads = blockDim.x;
  int start = index * n / threads;
  int end = (index + 1) * n / threads;
  int sum = 0;
  for (int i = start; i < end; i++) {
    sum += mat1[i] * mat2[i];
  }
  out[index] = sum;
}
__global__ void treeFoldAdd(int n, int *tmp_out) {
  int index = threadIdx.x;
  if (index < n / 2) {
    tmp_out[index] = tmp_out[2 * index] + tmp_out[2 * index + 1];
  }
}

int main(void) {
  int N = 64, p = 32;
  int *mat1, *mat2, *out_mat, *tmp_out;
  cudaMallocManaged(&mat1, N * N * sizeof(int));
  cudaMallocManaged(&mat2, N * N * sizeof(int));
  cudaMallocManaged(&out_mat, N * N * sizeof(int));
  cudaMallocManaged(&tmp_out, p * sizeof(int));

  int *h_out_mat;
  h_out_mat = (int *)calloc(N * N, sizeof(int));

  for (int i = 0; i < N; i++) {
    for (int j = 0; j < N; j++) {
      mat1[i * N + j] = (i + 1) % N;
      mat2[i * N + j] = (i + 2) % N;
    }
  }
  for (int i = 0; i < N; i++) {
    for (int j = 0; j < N; j++) {
      for (int k = 0; k < N; k++) {
        h_out_mat[i * N + j] += mat1[i * N + k] * mat2[k * N + j];
      }
    }
  }
  transposeSqrMat(mat2, N);
  profileCudaKernel("Add kernel", [&]() {
    for (int i = 0; i < N; i++) {
      for (int j = 0; j < N; j++) {
        int level = N;
        if (p <= N / 2) {
          chunkedAdd<<<1, p>>>(N, mat1 + i * N, mat2 + j * N, tmp_out);
          cudaDeviceSynchronize();
          level = p;
        }
        while (level != 1) {
          treeFoldAdd<<<1, p>>>(level, tmp_out);
          cudaDeviceSynchronize();
          level /= 2;
        }
        out_mat[i * N + j] = tmp_out[0];
      }
    }
  });

  std::cout << compArr<int>(h_out_mat, out_mat, N * N) << std::endl;
  //  Free memory
  cudaFree(mat1);
  cudaFree(mat2);
  cudaFree(out_mat);
  cudaFree(tmp_out);
  free(h_out_mat);
  return 0;
}