#!/bin/bash
# Script de prueba simple para verificar que MPI funciona correctamente

echo "=== Prueba de Multiplicación de Matrices con MPI ==="
echo ""

# Verificar que MPI está instalado
if ! command -v mpicc &> /dev/null; then
    echo "ERROR: MPI no está instalado."
    echo "Por favor, instala MPI primero:"
    echo "  sudo apt-get install -y openmpi-bin openmpi-common libopenmpi-dev"
    exit 1
fi

# Compilar si no existe el ejecutable
if [ ! -f "./mpi_matrix_mult" ]; then
    echo "Compilando MPIMatrixMult.c..."
    ./compile_mpi.sh
    if [ $? -ne 0 ]; then
        echo "ERROR: Fallo en la compilación"
        exit 1
    fi
fi

echo "Ejecutando pruebas..."
echo ""

# Prueba 1: Matriz pequeña con 1 proceso
echo "Prueba 1: Matriz 10x10 con 1 proceso"
mpirun -np 1 ./mpi_matrix_mult 10
echo ""

# Prueba 2: Matriz pequeña con 2 procesos
echo "Prueba 2: Matriz 10x10 con 2 procesos"
mpirun -np 2 ./mpi_matrix_mult 10
echo ""

# Prueba 3: Matriz mediana con 4 procesos
echo "Prueba 3: Matriz 100x100 con 4 procesos"
mpirun -np 4 ./mpi_matrix_mult 100
echo ""

echo "=== Pruebas completadas ==="

