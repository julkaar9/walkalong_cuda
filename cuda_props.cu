#include <cuda_runtime.h>
#include <iostream>

int main() {
  int device;
  cudaGetDevice(&device);

  cudaDeviceProp prop;
  cudaGetDeviceProperties(&prop, device);

  std::cout << "Maximum threads per block: " << prop.maxThreadsPerBlock
            << std::endl;
  std::cout << "Maximum threads dim per block (x, y, z): "
            << prop.maxThreadsDim[0] << ", " << prop.maxThreadsDim[1] << ", "
            << prop.maxThreadsDim[2] << std::endl;

  return 0;
}
