#!/usr/bin/env python3
import csv
from collections import defaultdict
import statistics

def analyze_benchmark(filename):
    data = defaultdict(list)
    
    with open(filename, 'r') as f:
        reader = csv.DictReader(f)
        for row in reader:
            key = (row['implementation'], int(row['processes']), int(row['matrix_size']))
            data[key].append(float(row['execution_time']))
    
    results = {}
    for key, times in data.items():
        impl, procs, size = key
        if times and all(t > 0 for t in times):
            results[key] = {
                'mean': statistics.mean(times),
                'median': statistics.median(times),
                'stdev': statistics.stdev(times) if len(times) > 1 else 0,
                'min': min(times),
                'max': max(times)
            }
    
    return results

def calculate_speedup(serial_time, parallel_time):
    if parallel_time > 0:
        return serial_time / parallel_time
    return 0

def calculate_efficiency(speedup, num_processes):
    if num_processes > 0:
        return speedup / num_processes
    return 0

if __name__ == '__main__':
    results = analyze_benchmark('csv/quick_benchmark.csv')
    
    print("=== ANÁLISIS DE RESULTADOS ===\n")
    
    # Agrupar por tamaño de matriz
    sizes = sorted(set(size for _, _, size in results.keys()))
    
    for size in sizes:
        print(f"\n--- Matriz {size}x{size} ---")
        
        # Obtener tiempo serial promedio
        serial_key = ('serial', 1, size)
        if serial_key in results:
            serial_time = results[serial_key]['mean']
            print(f"Tiempo Serial (promedio): {serial_time:.6f} segundos")
        
        # Comparar con MPI
        for procs in [1, 2, 4, 8]:
            mpi_key = ('mpi', procs, size)
            if mpi_key in results:
                mpi_time = results[mpi_key]['mean']
                speedup = calculate_speedup(serial_time, mpi_time) if serial_key in results else 0
                efficiency = calculate_efficiency(speedup, procs)
                print(f"MPI {procs} procesos: {mpi_time:.6f}s | Speedup: {speedup:.2f}x | Eficiencia: {efficiency:.2%}")

