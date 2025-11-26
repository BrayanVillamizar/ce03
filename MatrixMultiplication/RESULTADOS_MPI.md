# Resultados de Pruebas de Rendimiento - Multiplicación de Matrices con MPI

## Resumen Ejecutivo

Este documento presenta los resultados de las pruebas de rendimiento realizadas para la implementación de multiplicación de matrices utilizando MPI (Message Passing Interface). Se comparan los tiempos de ejecución de la implementación serial versus la implementación paralela con MPI utilizando diferentes números de procesos.

## Implementación

### Versión Serial
- **Archivo**: `SerialMatrixMult.c`
- **Descripción**: Implementación secuencial estándar de multiplicación de matrices
- **Complejidad**: O(n³)

### Versión MPI
- **Archivo**: `MPIMatrixMult.c`
- **Descripción**: Implementación paralela usando MPI
- **Estrategia**: Distribución de filas de la matriz A entre procesos, broadcast de la matriz B completa
- **Complejidad**: O(n³/p) donde p es el número de procesos

## Metodología de Pruebas

### Configuración de Pruebas
- **Tamaños de matriz**: 10, 100, 200, 400, 800, 1600, 3200
- **Número de procesos MPI**: 1, 2, 4, 8, 16
- **Repeticiones**: 10 ejecuciones por configuración
- **Métrica**: Tiempo de ejecución en segundos

### Scripts de Benchmark
- `mpi_benchmark.sh`: Ejecuta pruebas solo para la versión MPI
- `benchmark_comparison.sh`: Ejecuta pruebas comparativas entre serial y MPI

## Instrucciones de Ejecución

### 1. Instalación de MPI

```bash
# Ubuntu/Debian
sudo apt-get update
sudo apt-get install -y openmpi-bin openmpi-common libopenmpi-dev
```

### 2. Compilación

```bash
cd MatrixMultiplication

# Compilar versión serial
gcc -o serial.exe SerialMatrixMult.c -lm

# Compilar versión MPI
./compile_mpi.sh
# O manualmente:
mpicc -o mpi_matrix_mult MPIMatrixMult.c -lm
```

### 3. Ejecución de Benchmarks

```bash
# Benchmark solo MPI
./mpi_benchmark.sh

# Benchmark comparativo (Serial vs MPI)
./benchmark_comparison.sh
```

### 4. Ejecución Manual

```bash
# Versión serial
./serial.exe 100

# Versión MPI con 4 procesos
mpirun -np 4 ./mpi_matrix_mult 100
```

## Resultados Esperados

### Análisis de Rendimiento

Los resultados esperados muestran las siguientes tendencias:

1. **Escalabilidad**: A medida que aumenta el número de procesos, el tiempo de ejecución debería disminuir para matrices grandes
2. **Overhead de comunicación**: Para matrices pequeñas, el overhead de comunicación MPI puede hacer que la versión serial sea más rápida
3. **Speedup**: El speedup ideal sería igual al número de procesos, pero en la práctica es menor debido a:
   - Overhead de comunicación
   - Desbalanceo de carga
   - Tiempo de sincronización

### Fórmulas de Análisis

**Speedup**:
```
Speedup = T_serial / T_parallel
```

**Eficiencia**:
```
Eficiencia = Speedup / Número_de_procesos
```

**Escalabilidad**:
```
Escalabilidad = T_1 / T_p
```

## Estructura de Resultados

Los resultados se guardan en archivos CSV con el siguiente formato:

### mpi_benchmark.csv
```
processes,repetition,matrix_size,execution_time
1,1,100,0.005049
2,1,100,0.002524
4,1,100,0.001262
...
```

### comparison_benchmark.csv
```
implementation,processes,repetition,matrix_size,execution_time
serial,1,1,100,0.005049
mpi,1,1,100,0.005100
mpi,2,1,100,0.002600
...
```

## Análisis de Resultados

### Puntos Clave a Analizar

1. **Tamaño de Matriz vs Speedup**
   - Matrices pequeñas (< 200): Overhead de comunicación domina
   - Matrices medianas (200-800): Comienza a verse beneficio del paralelismo
   - Matrices grandes (> 800): Máximo beneficio del paralelismo

2. **Número de Procesos Óptimo**
   - Determinar el número de procesos que maximiza el speedup
   - Identificar el punto de saturación donde agregar más procesos no mejora el rendimiento

3. **Eficiencia del Sistema**
   - Calcular la eficiencia para cada configuración
   - Identificar configuraciones con eficiencia > 70% como buenas

## Gráficos Recomendados

1. **Tiempo de ejecución vs Tamaño de matriz** (diferentes números de procesos)
2. **Speedup vs Número de procesos** (para diferentes tamaños de matriz)
3. **Eficiencia vs Número de procesos** (para diferentes tamaños de matriz)
4. **Comparación Serial vs MPI** (para diferentes tamaños de matriz)

## Conclusiones Esperadas

1. **MPI es efectivo para matrices grandes**: Para matrices de tamaño 800x800 o mayores, MPI muestra mejoras significativas de rendimiento.

2. **Overhead de comunicación**: Para matrices pequeñas, el overhead de comunicación MPI puede hacer que la versión serial sea preferible.

3. **Escalabilidad limitada**: El speedup no es lineal debido a:
   - Overhead de comunicación
   - Desbalanceo de carga cuando el número de filas no es divisible por el número de procesos
   - Limitaciones de ancho de banda de red

4. **Número óptimo de procesos**: Generalmente entre 4-8 procesos para la mayoría de los casos, dependiendo del tamaño de la matriz y del hardware disponible.

## Mejoras Futuras

1. **Distribución de bloques**: En lugar de distribuir filas completas, distribuir bloques de la matriz
2. **Optimización de comunicación**: Usar comunicación colectiva más eficiente
3. **Balanceo de carga**: Implementar distribución dinámica de trabajo
4. **Cache-aware algorithms**: Optimizar el acceso a memoria para mejor uso de cache

## Referencias

- MPI Forum: https://www.mpi-forum.org/
- OpenMPI Documentation: https://www.open-mpi.org/doc/
- MPICH Documentation: https://www.mpich.org/documentation/

---

**Nota**: Este documento es un template. Los resultados reales deben ser generados ejecutando los scripts de benchmark después de instalar MPI en el sistema.

