import subprocess
import re
import matplotlib.pyplot as plt

build_dir = "build"


def get_benchmarks(executables: dict[str, dict]):
    results = {file: [] for file in executables}
    for file, info in executables.items():
        zipped = zip(info["n"], info["p"] if info["p"] else [None] * len(info["n"]))
        for n, p in zipped:
            cmd = [info["exe"], "--exp", str(n)] + (["--p", str(p)] if p else [])
            # print(file, cmd)
            result = subprocess.run(cmd, capture_output=True, text=True)

            output = result.stdout.strip()

            match = re.search(r"(\d+\.?\d*)\s*µs", output)
            if match:
                time_us = float(match.group(1))
            else:
                print(f"Could not parse time from output: {output}")
                time_us = None

            results[file].append(time_us)
    return results


array_addition_N = 29
array_addition = {
    "add_two_arrays_cpu": {
        "exe": "build/add_two_arrays_cpu",
        "n": [i for i in range(2, array_addition_N)],
        "p": None,
    },
    "add_two_arrays_1": {
        "exe": "build/add_two_arrays_1",
        "n": [i for i in range(2, array_addition_N)],
        "p": [min(i - 1, 13) for i in range(2, array_addition_N)],
    },
    "add_two_arrays_2": {
        "exe": "build/add_two_arrays_2",
        "n": [i for i in range(2, array_addition_N)],
        "p": [min(i - 1, 13) for i in range(2, array_addition_N)],
    },
}

sum_reduce_N = 29
sum_reduce = {
    "sum_reduce_cpu": {
        "exe": "build/sum_reduce_cpu",
        "n": [i for i in range(2, sum_reduce_N)],
        "p": None,
    },
    "sum_reduce_br": {
        "exe": "build/sum_reduce_br",
        "n": [i for i in range(2, sum_reduce_N)],
        "p": [min(i - 1, 13) for i in range(2, sum_reduce_N)],
    },
}

dot_product_N = 27
dot_product = {
    "dot_product_cpu": {
        "exe": "build/dot_product_cpu",
        "n": [i for i in range(2, dot_product_N)],
        "p": None,
    },
    "dot_product": {
        "exe": "build/dot_product",
        "n": [i for i in range(2, dot_product_N)],
        "p": [min(i - 1, 13) for i in range(2, dot_product_N)],
    },
}
dot_product_results = get_benchmarks(dot_product)
for file in dot_product_results:
    plt.plot(dot_product_results[file], marker="o")
plt.show()
