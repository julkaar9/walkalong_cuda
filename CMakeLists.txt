cmake_minimum_required(VERSION 3.18)
project(MyBenchmarks LANGUAGES CXX CUDA)

set(CMAKE_CXX_STANDARD 17)
set(CMAKE_CUDA_STANDARD 17)

include_directories(${CMAKE_SOURCE_DIR}/include)

# CPU utils
set(CPU_UTILS src/utils.cpp)

# GPU utils
set(GPU_UTILS src/utils.cpp src/utils.cu)

# ---- Array Addition ----
add_executable(add_two_arrays_cpu
    array_addition/add_two_arrays_cpu.cpp
    ${CPU_UTILS}
)

add_executable(add_two_arrays_1
    array_addition/add_two_arrays_1.cu
    ${GPU_UTILS}
)
add_executable(add_two_arrays_2
    array_addition/add_two_arrays_2.cu
    ${GPU_UTILS}
)

# ---- Sum Reduce ----
add_executable(sum_reduce_cpu
    sum_reduce/sum_reduce_cpu.cpp
    ${CPU_UTILS}
)
add_executable(sum_reduce_br
    sum_reduce/sum_reduce_br.cu
    ${GPU_UTILS}
) 

# ---- Dot Product ----
add_executable(dot_product_cpu
    dot_product/dot_product_cpu.cpp
    ${CPU_UTILS}
)
add_executable(dot_product
    dot_product/dot_product.cu
    ${GPU_UTILS}
)

# target_link_libraries(add_two_arrays_gpu CUDA::cudart)
