#pragma once
#include <functional>
#include <random>
#include <type_traits>

namespace utils {

template <typename T>
void generate_random_array(int *arr, std::size_t n, unsigned int seed,
                           T lower = T(0), T upper = T(100)) {
  static_assert(std::is_arithmetic<T>::value, "T must be a numeric type");

  std::mt19937 rng(seed); // Mersenne Twister PRNG

  if constexpr (std::is_integral<T>::value) {
    std::uniform_int_distribution<T> dist(lower, upper);
    for (std::size_t i = 0; i < n; ++i)
      arr[i] = dist(rng);
  } else if constexpr (std::is_floating_point<T>::value) {
    std::uniform_real_distribution<T> dist(lower, upper);
    for (std::size_t i = 0; i < n; ++i)
      arr[i] = dist(rng);
  }
}
template <typename T> void transposeSqrMat(T *arr, int n) {
  for (int i = 0; i < n; i++) {
    for (int j = i + 1; j < n; j++) {
      std::swap(arr[i * n + j], arr[j * n + i]);
    }
  }
}
void benchmark(const std::function<void()> &func, int epochs = 10,
               const std::string &label = "");

int get_arg_value(int argc, char *argv[], const std::string &flag,
                  int default_value);
} // namespace utils
namespace cu_utils {
void benchmark(std::function<void()> kernelLaunch, int epochs = 10,
               const std::string &label = "");
}