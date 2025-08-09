

#include "../include/utils.hpp"
#include <functional>
#include <iostream>

namespace cu_utils {
void benchmark(std::function<void()> kernelLaunch, int epochs,
               const std::string &label) {
  cudaEvent_t start, stop;
  cudaEventCreate(&start);
  cudaEventCreate(&stop);
  cudaEventRecord(start);
  for (int i = 0; i < epochs; i++)
    kernelLaunch(); // Kernel launch happens here

  cudaEventRecord(stop);
  cudaEventSynchronize(stop);

  float ms = 0;
  cudaEventElapsedTime(&ms, start, stop);
  std::cout << "[CUDA Benchmark] " << label << ": " << ms * 1000 / epochs
            << " µs\n";

  cudaEventDestroy(start);
  cudaEventDestroy(stop);
}
} // namespace cu_utils
