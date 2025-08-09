

#include "../include/utils.hpp"

__global__ void matVecMult(int *mat, int n, int *vec, int *out) {
  int index = threadIdx.x;
  int p = blockDim.x;
  int r = n / p;
  int start = index * r;
  int end = (index + 1) * r;
  for (int i = start; i < end; i++) {
    for (int j = 0; j < n; j++) {
      out[i] += mat[i] * vec[j];
    }
  }
}

int main(int argc, char *argv[]) {
  int n = 1 << utils::get_arg_value(argc, argv, "--exp", 12);
  int p = 1 << utils::get_arg_value(argc, argv, "--p", 10);

  int *mat;
  cudaMallocManaged(&mat, n * n * sizeof(int));
  utils::generate_random_array<int>(mat, n * n, 42, 0, 10);
  utils::transposeSqrMat<int>(mat, n);

  int *vec;
  cudaMallocManaged(&vec, n * sizeof(int));
  utils::generate_random_array<int>(vec, n, 42, 0, 10);

  int *out;
  cudaMallocManaged(&out, n * sizeof(int));

  // int *h_out;
  // h_out = (int *)calloc(n, sizeof(int));

  // for (int i = 0; i < n; i++) {
  //   for (int j = 0; j < n; j++) {
  //     h_out[i] += mat[i * n + j] * vec[j];
  //   }
  // }
  cu_utils::benchmark([&]() { matVecMult<<<1, p>>>(mat, n, vec, out); });

  // std::cout << compArr<int>(h_out, out, n) << std::endl;
}