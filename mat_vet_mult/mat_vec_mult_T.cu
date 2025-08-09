

#include "../include/utils.hpp"

__global__ void matVecMult(int *mat, int n, int m, int *vec, int *out) {
  int index = threadIdx.x;
  int start = index * m;
  int end = (index + 1) * m;
  for (int i = start; i < end; i++) {
    out[index] += mat[i] * vec[i - start];
  }
}

int main(int argc, char *argv[]) {

  int n = 1 << utils::get_arg_value(argc, argv, "--exp", 12);
  int *mat;
  cudaMallocManaged(&mat, n * n * sizeof(int));
  utils::generate_random_array<int>(mat, n * n, 42, 0, 10);

  // colum major

  int *vec, *out;
  cudaMallocManaged(&vec, n * sizeof(int));
  cudaMallocManaged(&out, n * sizeof(int));
  for (int i = 0; i < n; i++) {
    vec[i] = 2;
  }
  // int *h_out;
  // h_out = (int *)calloc(n, sizeof(int));

  // for (int i = 0; i < n; i++) {
  //   for (int j = 0; j < n; j++) {
  //     h_out[i] += mat[i * n + j] * vec[j];
  //   }
  // }
  cu_utils::benchmark([&]() { matVecMult<<<1, n>>>(mat, n, n, vec, out); });

  // std::cout << compArr<int>(h_out, out, n) << std::endl;
}