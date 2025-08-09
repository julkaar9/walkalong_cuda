
#include "../include/utils.hpp"

__global__ void add(int n, int *x, int *y) {
  int index = threadIdx.x;
  int stride = blockDim.x;
  for (int i = index; i < n; i += stride) {
    y[i] = x[i] + y[i];
  }
}

int main(int argc, char *argv[]) {
  int N = 1 << utils::get_arg_value(argc, argv, "--exp", 20);
  int p = 1 << utils::get_arg_value(argc, argv, "--p", 10);
  if (p >= N)
    p = N / 2;
  int *x, *y;
  cudaMallocManaged(&x, N * sizeof(int));
  cudaMallocManaged(&y, N * sizeof(int));

  cu_utils::benchmark([&]() {
    add<<<1, p>>>(N, x, y);
    cudaDeviceSynchronize();
  });

  cudaFree(x);
  cudaFree(y);
  return 0;
}