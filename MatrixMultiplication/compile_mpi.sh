#!/bin/bash
# Script para compilar el programa de multiplicación de matrices con MPI

echo "Compilando MPIMatrixMult.c..."

mpicc -o mpi_matrix_mult MPIMatrixMult.c -lm

if [ $? -eq 0 ]; then
    echo "Compilación exitosa: mpi_matrix_mult"
else
    echo "Error en la compilación"
    exit 1
fi

