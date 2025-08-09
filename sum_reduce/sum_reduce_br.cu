
#include "../include/utils.hpp"

__global__ void chunkedAdd(int n, int *x, int *out) {
  int index = threadIdx.x;
  int p = blockDim.x;
  int start = index * n / p;
  int end = (index + 1) * n / p;
  int sum = 0;
  for (int i = start; i < end; i++) {
    sum += x[i];
  }
  out[index] = sum;
}
__global__ void treeFoldAdd(int n, int *x) {
  int index = threadIdx.x;
  if (index < n / 2) {
    x[index] = x[2 * index] + x[2 * index + 1];
  }
}
int main(int argc, char *argv[]) {
  int N = 1 << utils::get_arg_value(argc, argv, "--exp", 20);
  int p = 1 << utils::get_arg_value(argc, argv, "--p", 10);

  if (p >= N)
    p = N / 2;

  int *x, *out;
  cudaMallocManaged(&x, N * sizeof(int));
  utils::generate_random_array<int>(x, N, 42, 0, 10);
  cudaMallocManaged(&out, p * sizeof(int));

  int h_sum = 0;
  for (int i = 0; i < N; i++) {
    h_sum += x[i];
  }
  cu_utils::benchmark([&]() {
    int level = N;
    if (p < N / 2) {
      chunkedAdd<<<1, p>>>(N, x, out);
      cudaDeviceSynchronize();
      level = p;
    }
    while (level != 1) {
      treeFoldAdd<<<1, p>>>(level, out);
      cudaDeviceSynchronize();

      level /= 2;
    }
  });

  // int d_sum = out[0];
  // std::cout << h_sum << " " << d_sum << std::endl;
  // std::cout << "Max error: " << fmax(0, abs(h_sum - d_sum)) << std::endl;

  cudaFree(x);
  cudaFree(out);
  return 0;
}