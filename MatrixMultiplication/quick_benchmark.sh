#!/bin/bash
# Script de benchmark rápido para pruebas
# Ejecuta con menos repeticiones para obtener resultados rápidos

mkdir -p csv

OUTPUT_FILE="csv/quick_benchmark.csv"
echo "implementation,processes,repetition,matrix_size,execution_time" > $OUTPUT_FILE

# Tamaños de matriz a probar (más pequeños para ejecución rápida)
MATRIX_SIZES=(50 100 200 400 800)

# Cantidad de procesos MPI a probar
PROCESS_COUNTS=(1 2 4 8)

# Cantidad de repeticiones (reducida para ejecución rápida)
REPETITIONS=5

echo "=== Ejecutando versión SERIAL ==="
for rep in $(seq 1 $REPETITIONS); do
    echo "  Repetición $rep..."
    for matrix_size in "${MATRIX_SIZES[@]}"; do
        execution_time=$(./serial.exe $matrix_size 2>&1 | grep -oE '[0-9]+\.[0-9]+' | head -1)
        echo "serial,1,$rep,$matrix_size,$execution_time" >> $OUTPUT_FILE
    done
done

echo ""
echo "=== Ejecutando versión MPI ==="
for processes in "${PROCESS_COUNTS[@]}"; do
    echo "Procesando con $processes proceso(s)..."
    for rep in $(seq 1 $REPETITIONS); do
        echo "  Repetición $rep..."
        for matrix_size in "${MATRIX_SIZES[@]}"; do
            execution_time=$(mpirun -np $processes --oversubscribe --quiet ./mpi_matrix_mult $matrix_size 2>&1 | grep -oE '[0-9]+\.[0-9]+' | head -1)
            if [ -z "$execution_time" ]; then
                execution_time="0.000000"
            fi
            echo "mpi,$processes,$rep,$matrix_size,$execution_time" >> $OUTPUT_FILE
        done
    done
done

echo ""
echo "Benchmark completado! Resultados en: $OUTPUT_FILE"

