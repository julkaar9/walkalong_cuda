
#include "../include/utils.hpp"
#include <cstdlib>

int main(int argc, char *argv[]) {
  int n = 1 << utils::get_arg_value(argc, argv, "--exp", 20);

  int *arr1 = new int[n], *arr2 = new int[n];

  utils::generate_random_array<int>(arr1, n, 42, 0, 10);
  utils::generate_random_array<int>(arr1, n, 42, 0, 10);
  utils::benchmark([&]() {
    for (int i = 0; i < n; i++) {
      arr1[i] += arr2[i];
    }
  });
  free(arr1);
  free(arr2);
}