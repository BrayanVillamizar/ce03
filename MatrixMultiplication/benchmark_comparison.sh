#!/bin/bash
# Script para benchmarking comparativo: Serial vs MPI
# Ejecuta ambos programas y compara resultados

# Crear directorio csv si no existe
mkdir -p csv

# Archivo de salida
OUTPUT_FILE="csv/comparison_benchmark.csv"

# Header del CSV
echo "implementation,processes,repetition,matrix_size,execution_time" > $OUTPUT_FILE

# Tamaños de matriz a probar
MATRIX_SIZES=(10 100 200 400 800 1600 3200)

# Cantidad de procesos MPI a probar
PROCESS_COUNTS=(1 2 4 8 16)

# Cantidad de repeticiones por configuración
REPETITIONS=10

echo "Iniciando benchmark comparativo (Serial vs MPI)..."
echo ""

# Primero ejecutar versión serial
echo "=== Ejecutando versión SERIAL ==="
for rep in $(seq 1 $REPETITIONS); do
    echo "  Repetición $rep..."
    for matrix_size in "${MATRIX_SIZES[@]}"; do
        execution_time=$(./serial.exe $matrix_size 2>&1 | grep -oE '[0-9]+\.[0-9]+' | head -1)
        echo "serial,1,$rep,$matrix_size,$execution_time" >> $OUTPUT_FILE
    done
done

# Luego ejecutar versión MPI con diferentes números de procesos
echo ""
echo "=== Ejecutando versión MPI ==="
for processes in "${PROCESS_COUNTS[@]}"; do
    echo "Procesando con $processes proceso(s)..."
    for rep in $(seq 1 $REPETITIONS); do
        echo "  Repetición $rep..."
        for matrix_size in "${MATRIX_SIZES[@]}"; do
            execution_time=$(mpirun -np $processes ./mpi_matrix_mult $matrix_size 2>&1 | grep -oE '[0-9]+\.[0-9]+' | head -1)
            echo "mpi,$processes,$rep,$matrix_size,$execution_time" >> $OUTPUT_FILE
        done
    done
done

echo ""
echo "Benchmark comparativo completado!"
echo "Resultados guardados en: $OUTPUT_FILE"

