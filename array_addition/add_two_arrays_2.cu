
#include "../include/utils.hpp"

__global__ void add(int np, int *x, int *y) {
  int index = threadIdx.x;

  int start = index * np;
  int end = (index + 1) * np;
  for (int i = start; i < end; i++) {
    y[i] = x[i] + y[i];
  }
}

int main(int argc, char *argv[]) {
  int *x, *y;
  int N = 1 << utils::get_arg_value(argc, argv, "--exp", 20);
  int p = 1 << utils::get_arg_value(argc, argv, "--p", 10);
  cudaMallocManaged(&x, N * sizeof(int));
  cudaMallocManaged(&y, N * sizeof(int));

  utils::generate_random_array<int>(x, N, 42, 0, 10);
  utils::generate_random_array<int>(y, N, 42, 0, 10);

  cu_utils::benchmark([&]() {
    add<<<1, p>>>(N / p, x, y);
    cudaDeviceSynchronize();
  });

  cudaFree(x);
  cudaFree(y);
  return 0;
}