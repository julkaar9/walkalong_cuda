
#include "../include/utils.hpp"
#include <chrono>
#include <functional>
#include <iostream>

namespace utils {

void benchmark(const std::function<void()> &func, int epochs,
               const std::string &label) {
  auto start = std::chrono::steady_clock::now();
  for (int i = 0; i < epochs; i++)
    func();
  auto end = std::chrono::steady_clock::now();
  std::chrono::duration<double, std::micro> elapsed = end - start;

  std::cout << "[Benchmark] " << label << ": " << elapsed.count() / 10
            << " µs\n";
}

int get_arg_value(int argc, char *argv[], const std::string &flag,
                  int default_value) {
  for (int i = 1; i < argc; ++i) {
    if (flag == argv[i]) {
      if (i + 1 < argc) {
        return std::stoi(argv[i + 1]);
      } else {
        std::cerr << "WARNING: Missing value for flag '" << flag << "'\n";
        return default_value;
      }
    }
  }
  return default_value;
}
} // namespace utils