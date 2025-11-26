#include <mpi.h>
#include <stdlib.h>
#include <time.h>
#include <stdio.h>

#define DEFAULT_SIZE 20
#define MAX_VALUE 5

void fillMatrixWithRandoms(int size, int* matrix) {
    for (int i = 0; i < size * size; i++) {
        matrix[i] = rand() % MAX_VALUE;
    }
}

void calculateMatrixRows(int size, int numRows, 
                         int* A, int* B, int* result) {
    for (int i = 0; i < numRows; i++) {
        for (int j = 0; j < size; j++) {
            int sum = 0;
            for (int k = 0; k < size; k++) {
                sum += A[i * size + k] * B[k * size + j];
            }
            result[i * size + j] = sum;
        }
    }
}

void printMatrix(int size, int* matrix) {
    for (int i = 0; i < size; i++) {
        for (int j = 0; j < size; j++) {
            printf("%i, ", matrix[i * size + j]);
        }
        printf("\n");
    }
}

int main(int argc, char** argv) {
    int rank, size;
    int matrixSize = DEFAULT_SIZE;
    double startTime, endTime;
    
    MPI_Init(&argc, &argv);
    MPI_Comm_rank(MPI_COMM_WORLD, &rank);
    MPI_Comm_size(MPI_COMM_WORLD, &size);
    
    if (argc > 1 && atoi(argv[1])) {
        matrixSize = atoi(argv[1]);
    }
    
    if (rank == 0) {
        srand(time(NULL));
    }
    
    int* matrixA = NULL;
    int* matrixB = NULL;
    int* result = NULL;
    int* localA = NULL;
    int* localResult = NULL;
    
    int rowsPerProcess = matrixSize / size;
    int remainder = matrixSize % size;
    int localRows = rowsPerProcess + (rank < remainder ? 1 : 0);
    
    if (rank == 0) {
        matrixA = (int*)malloc(sizeof(int) * matrixSize * matrixSize);
        matrixB = (int*)malloc(sizeof(int) * matrixSize * matrixSize);
        result = (int*)malloc(sizeof(int) * matrixSize * matrixSize);
        
        if (!matrixA || !matrixB || !result) {
            fprintf(stderr, "Error allocating memory\n");
            MPI_Abort(MPI_COMM_WORLD, 1);
        }
        
        fillMatrixWithRandoms(matrixSize, matrixA);
        fillMatrixWithRandoms(matrixSize, matrixB);
    }
    
    localA = (int*)malloc(sizeof(int) * localRows * matrixSize);
    localResult = (int*)malloc(sizeof(int) * localRows * matrixSize);
    
    if (!localA || !localResult) {
        fprintf(stderr, "Error allocating local memory\n");
        MPI_Abort(MPI_COMM_WORLD, 1);
    }
    
    int* sendCounts = NULL;
    int* displs = NULL;
    
    if (rank == 0) {
        sendCounts = (int*)malloc(sizeof(int) * size);
        displs = (int*)malloc(sizeof(int) * size);
        
        for (int i = 0; i < size; i++) {
            int rows = rowsPerProcess + (i < remainder ? 1 : 0);
            sendCounts[i] = rows * matrixSize;
            displs[i] = (i * rowsPerProcess + (i < remainder ? i : remainder)) * matrixSize;
        }
    }
    
    if (rank == 0) {
        startTime = MPI_Wtime();
    }
    
    MPI_Scatterv(rank == 0 ? matrixA : NULL, sendCounts, displs, MPI_INT,
                 localA, localRows * matrixSize, MPI_INT, 0, MPI_COMM_WORLD);
    
    if (rank == 0) {
        MPI_Bcast(matrixB, matrixSize * matrixSize, MPI_INT, 0, MPI_COMM_WORLD);
    } else {
        matrixB = (int*)malloc(sizeof(int) * matrixSize * matrixSize);
        if (!matrixB) {
            fprintf(stderr, "Error allocating memory for matrixB\n");
            MPI_Abort(MPI_COMM_WORLD, 1);
        }
        MPI_Bcast(matrixB, matrixSize * matrixSize, MPI_INT, 0, MPI_COMM_WORLD);
    }
    
    calculateMatrixRows(matrixSize, localRows, localA, matrixB, localResult);
    
    MPI_Gatherv(localResult, localRows * matrixSize, MPI_INT,
                rank == 0 ? result : NULL, sendCounts, displs, MPI_INT,
                0, MPI_COMM_WORLD);
    
    if (rank == 0) {
        endTime = MPI_Wtime();
        double elapsed = endTime - startTime;
        printf("%.6f,", elapsed);
        // printMatrix(matrixSize, result);
    }
    
    if (rank == 0) {
        free(matrixA);
        free(matrixB);
        free(result);
        free(sendCounts);
        free(displs);
    } else {
        free(matrixB);
    }
    
    free(localA);
    free(localResult);
    
    MPI_Finalize();
    return 0;
}

