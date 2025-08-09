#include <algorithm>
#include <cmath>
#include <cstdlib>
#include <iostream>
template <typename T> void printArr(T *arr, int n) {
  for (int i = 0; i < n; i++)
    std::cout << arr[i] << " ";
  std::cout << std::endl;
}

template <typename T> T compArr(T *arr1, T *arr2, int n) {
  T sum = 0;
  for (int i = 0; i < n; i++)
    sum += std::abs(arr1[i] - arr2[i]);
  return sum;
}

template <typename T> T sumArr(T *arr1, int n) {
  T sum = 0;
  for (int i = 0; i < n; i++)
    sum += arr1[i];
  return sum;
}

template <typename T> void printMat(T *arr, int n, int m) {
  for (int i = 0; i < n; i++) {
    for (int j = 0; j < m; j++) {
      std::cout << arr[i * n + j] << " ";
    }
    std::cout << std::endl;
  }
}

template <typename T> void transposeSqrMat(T *arr, int n) {
  for (int i = 0; i < n; i++) {
    for (int j = i + 1; j < n; j++) {
      std::swap(arr[i * n + j], arr[j * n + i]);
    }
  }
}