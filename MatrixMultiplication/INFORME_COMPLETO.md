# Informe Completo: Multiplicación de Matrices con MPI

## Resumen Ejecutivo

Este informe presenta los resultados de las pruebas de rendimiento de una implementación de multiplicación de matrices utilizando MPI. Se realizaron pruebas comparativas entre la implementación serial y la implementación paralela con MPI usando 1, 2, 4 y 8 procesos.

### Hallazgos Principales

- **Overhead de Comunicación**: Para matrices pequeñas (< 200x200), el overhead de comunicación MPI hace que la versión serial sea más rápida.
- **Punto de Inflexión**: El paralelismo comienza a ser beneficioso a partir de matrices de aproximadamente 200x200.
- **Speedup Máximo**: Se alcanza un speedup de 1.86x con 8 procesos para matrices 800x800.
- **Eficiencia Óptima**: La mejor eficiencia (74.6%) se obtiene con 2 procesos para matrices grandes, correspondiente al número de cores físicos del sistema.
- **Limitación de Hardware**: El sistema tiene solo 2 cores físicos, lo que limita la escalabilidad real del paralelismo.

### Recomendación Principal

Para matrices grandes (> 400x400), usar MPI con 2 procesos proporciona el mejor balance entre speedup y eficiencia. Para matrices pequeñas, la implementación serial es preferible.

---

## Tabla de Contenidos

1. [Introducción](#introducción)
2. [Descripción de la Implementación](#descripción-de-la-implementación)
3. [Metodología de Pruebas](#metodología-de-pruebas)
4. [Resultados Obtenidos](#resultados-obtenidos)
5. [Análisis de Resultados](#análisis-de-resultados)
6. [Conclusiones](#conclusiones)
7. [Recomendaciones](#recomendaciones)

---

## Introducción

Este documento presenta la implementación, pruebas y análisis de rendimiento de una solución de multiplicación de matrices utilizando MPI (Message Passing Interface). El objetivo es comparar el rendimiento de la implementación paralela con MPI frente a la implementación serial tradicional.

### Objetivos

- Implementar multiplicación de matrices usando MPI
- Realizar pruebas de rendimiento comparativas
- Analizar la escalabilidad y eficiencia de la solución paralela
- Documentar los resultados y conclusiones

---

## Descripción de la Implementación

### Arquitectura de la Solución MPI

La implementación utiliza una estrategia de distribución por filas:

1. **Distribución de Datos**: Las filas de la matriz A se distribuyen entre los procesos MPI usando `MPI_Scatterv`, que permite distribución no uniforme cuando el número de filas no es divisible por el número de procesos.

2. **Broadcast de Matriz B**: La matriz B completa se envía a todos los procesos usando `MPI_Bcast`, ya que cada proceso necesita toda la matriz B para calcular su porción del resultado.

3. **Cálculo Paralelo**: Cada proceso calcula las filas asignadas del resultado multiplicando sus filas locales de A por toda la matriz B.

4. **Recolección de Resultados**: Los resultados parciales se recopilan en el proceso raíz usando `MPI_Gatherv`.

### Características Técnicas

- **Lenguaje**: C
- **Biblioteca MPI**: OpenMPI 4.1.6
- **Estrategia de Paralelización**: Distribución por filas
- **Manejo de Desbalanceo**: Uso de `MPI_Scatterv` y `MPI_Gatherv` para manejar casos donde el número de filas no es divisible por el número de procesos

### Código Clave

```c
// Distribución de filas de A
MPI_Scatterv(rank == 0 ? matrixA : NULL, sendCounts, displs, MPI_INT,
             localA, localRows * matrixSize, MPI_INT, 0, MPI_COMM_WORLD);

// Broadcast de matriz B
MPI_Bcast(matrixB, matrixSize * matrixSize, MPI_INT, 0, MPI_COMM_WORLD);

// Cálculo local
calculateMatrixRows(matrixSize, localRows, localA, matrixB, localResult);

// Recolección de resultados
MPI_Gatherv(localResult, localRows * matrixSize, MPI_INT,
            rank == 0 ? result : NULL, sendCounts, displs, MPI_INT,
            0, MPI_COMM_WORLD);
```

---

## Metodología de Pruebas

### Configuración del Sistema

- **Sistema Operativo**: Linux (Ubuntu)
- **Procesadores**: 2 cores físicos
- **MPI**: OpenMPI 4.1.6
- **Compilador**: GCC

### Parámetros de Prueba

- **Tamaños de Matriz**: 50x50, 100x100, 200x200, 400x400, 800x800
- **Número de Procesos MPI**: 1, 2, 4, 8
- **Repeticiones**: 5 ejecuciones por configuración
- **Métrica**: Tiempo de ejecución en segundos (medido con `MPI_Wtime()`)

### Nota sobre Oversubscription

Debido a que el sistema tiene solo 2 cores físicos, se utilizó la opción `--oversubscribe` de OpenMPI para permitir ejecutar más procesos que cores disponibles. Esto permite evaluar el comportamiento con más procesos, aunque con overhead adicional por el cambio de contexto.

---

## Resultados Obtenidos

### Tiempos de Ejecución Promedio (segundos)

| Tamaño | Serial | MPI-1 | MPI-2 | MPI-4 | MPI-8 |
|--------|--------|-------|-------|-------|-------|
| 50x50  | 0.000908 | 0.001358 | 0.001911 | 0.001662 | 0.014882 |
| 100x100 | 0.010250 | 0.012474 | 0.012006 | 0.008436 | 0.021314 |
| 200x200 | 0.083189 | 0.125797 | 0.072939 | 0.085772 | 0.079825 |
| 400x400 | 0.826688 | 0.920424 | 0.761951 | 0.760571 | 0.607315 |
| 800x800 | 8.098559 | 13.085951 | 5.427994 | 6.391300 | 4.351229 |

### Speedup (T_serial / T_parallel)

| Tamaño | MPI-1 | MPI-2 | MPI-4 | MPI-8 |
|--------|-------|-------|-------|-------|
| 50x50  | 0.67x | 0.48x | 0.55x | 0.06x |
| 100x100 | 0.82x | 0.85x | 1.21x | 0.48x |
| 200x200 | 0.66x | 1.14x | 0.97x | 1.04x |
| 400x400 | 0.90x | 1.08x | 1.09x | 1.36x |
| 800x800 | 0.62x | 1.49x | 1.27x | 1.86x |

### Eficiencia (Speedup / Número de Procesos)

| Tamaño | MPI-1 | MPI-2 | MPI-4 | MPI-8 |
|--------|-------|-------|-------|-------|
| 50x50  | 66.89% | 23.76% | 13.66% | 0.76% |
| 100x100 | 82.17% | 42.69% | 30.37% | 6.01% |
| 200x200 | 66.13% | 57.03% | 24.25% | 13.03% |
| 400x400 | 89.82% | 54.25% | 27.17% | 17.02% |
| 800x800 | 61.89% | 74.60% | 31.68% | 23.27% |

---

## Análisis de Resultados

### 1. Overhead de Comunicación en Matrices Pequeñas

**Observación**: Para matrices pequeñas (50x50, 100x100), la versión serial es más rápida que la paralela.

**Análisis**:
- **50x50**: El overhead de inicialización MPI, comunicación y sincronización supera el tiempo de cómputo.
- **100x100**: Comienza a verse algún beneficio con 4 procesos, pero aún con overhead significativo.
- **Causa**: El tiempo de comunicación (`MPI_Scatterv`, `MPI_Bcast`, `MPI_Gatherv`) es comparable o mayor que el tiempo de cómputo para matrices pequeñas.

**Conclusión**: Para matrices pequeñas, el overhead de comunicación domina y hace que la versión serial sea preferible.

### 2. Punto de Inflexión

**Observación**: A partir de matrices 200x200, comienza a observarse speedup positivo con 2 procesos.

**Análisis**:
- **200x200 con 2 procesos**: Speedup de 1.14x, eficiencia del 57%
- El tiempo de cómputo ahora supera el overhead de comunicación
- La distribución de trabajo comienza a ser efectiva

**Conclusión**: El punto de inflexión donde el paralelismo comienza a ser beneficioso está alrededor de matrices 200x200.

### 3. Escalabilidad con Matrices Grandes

**Observación**: Para matrices grandes (400x400, 800x800), el speedup mejora significativamente.

**Análisis**:
- **400x400**: Mejor speedup con 8 procesos (1.36x)
- **800x800**: Mejor speedup con 8 procesos (1.86x) y con 2 procesos (1.49x)
- La eficiencia disminuye al aumentar procesos debido a:
  - Overhead de comunicación creciente
  - Desbalanceo de carga (solo 2 cores físicos)
  - Context switching por oversubscription

**Conclusión**: Para matrices grandes, el paralelismo es efectivo, pero la escalabilidad está limitada por el número de cores físicos disponibles.

### 4. Comportamiento con 1 Proceso MPI

**Observación**: MPI con 1 proceso es más lento que la versión serial.

**Análisis**:
- Overhead de inicialización MPI
- Overhead de llamadas a funciones MPI (aunque no haya comunicación real)
- Estructuras de datos adicionales para manejar la distribución

**Conclusión**: Para un solo proceso, la versión serial es siempre preferible.

### 5. Eficiencia y Ley de Amdahl

**Observación**: La eficiencia disminuye al aumentar el número de procesos.

**Análisis**:
- **Ley de Amdahl**: El speedup está limitado por la fracción serial del código
- En este caso, la comunicación MPI es la fracción "serial" que limita el speedup
- Con 2 cores físicos y 8 procesos, hay mucho context switching que reduce la eficiencia

**Conclusión**: La eficiencia máxima se alcanza con 2 procesos (número de cores físicos) para matrices grandes.

### 6. Análisis por Tamaño de Matriz

#### Matrices 50x50 y 100x100
- **Problema**: Overhead de comunicación >> tiempo de cómputo
- **Recomendación**: Usar versión serial

#### Matrices 200x200
- **Problema**: Punto de transición, speedup marginal
- **Recomendación**: 2 procesos para mejor eficiencia (57%)

#### Matrices 400x400
- **Problema**: Speedup positivo pero limitado
- **Recomendación**: 2-4 procesos para balance entre speedup y eficiencia

#### Matrices 800x800
- **Problema**: Mejor speedup pero eficiencia decreciente
- **Recomendación**: 2 procesos para mejor eficiencia (74.6%) o 8 procesos para máximo speedup (1.86x)

---

## Conclusiones

### Conclusiones Principales

1. **Overhead de Comunicación**: El overhead de comunicación MPI es significativo y domina para matrices pequeñas (< 200x200).

2. **Punto de Inflexión**: El paralelismo comienza a ser beneficioso a partir de matrices de aproximadamente 200x200.

3. **Escalabilidad Limitada**: Debido a tener solo 2 cores físicos, la escalabilidad está limitada. El mejor rendimiento se obtiene con 2 procesos (número de cores).

4. **Speedup Máximo**: Se alcanza un speedup máximo de 1.86x con 8 procesos para matrices 800x800, pero con baja eficiencia (23.27%).

5. **Eficiencia Óptima**: La mejor eficiencia se obtiene con 2 procesos para matrices grandes (74.6% para 800x800).

6. **Oversubscription**: Ejecutar más procesos que cores disponibles reduce la eficiencia debido al context switching.

### Limitaciones Identificadas

1. **Hardware**: Solo 2 cores físicos limitan la escalabilidad real
2. **Estrategia de Distribución**: La distribución por filas puede no ser óptima para todos los casos
3. **Comunicación**: El broadcast de la matriz B completa puede ser un cuello de botella para matrices muy grandes
4. **Desbalanceo**: Cuando el número de filas no es divisible por el número de procesos, hay desbalanceo de carga

---

## Recomendaciones

### Para Mejorar el Rendimiento

1. **Optimización de Comunicación**:
   - Considerar distribución por bloques en lugar de filas
   - Usar comunicación asíncrona cuando sea posible
   - Reducir el número de comunicaciones colectivas

2. **Balanceo de Carga**:
   - Implementar distribución dinámica de trabajo
   - Usar algoritmos que distribuyan bloques en lugar de filas completas

3. **Hardware**:
   - Ejecutar en un sistema con más cores físicos para mejor escalabilidad
   - Usar sistemas con interconexión de alta velocidad (InfiniBand) para reducir latencia

4. **Algoritmos Alternativos**:
   - Considerar algoritmos de multiplicación de matrices más eficientes (Strassen, etc.)
   - Implementar optimizaciones de cache-aware

### Para Uso Práctico

1. **Matrices Pequeñas (< 200x200)**: Usar implementación serial
2. **Matrices Medianas (200-400)**: Usar MPI con 2 procesos
3. **Matrices Grandes (> 400)**: Usar MPI con 2-4 procesos dependiendo del trade-off entre speedup y eficiencia
4. **Sistemas con Más Cores**: Aumentar el número de procesos proporcionalmente

### Trabajo Futuro

1. Implementar distribución por bloques
2. Comparar con otras estrategias de paralelización (OpenMP, CUDA)
3. Optimizar la comunicación usando técnicas avanzadas de MPI
4. Implementar versiones híbridas (MPI + OpenMP)
5. Análisis de rendimiento con herramientas de profiling (gprof, perf)

---

## Referencias

- MPI Forum: https://www.mpi-forum.org/
- OpenMPI Documentation: https://www.open-mpi.org/doc/
- Amdahl's Law: https://en.wikipedia.org/wiki/Amdahl%27s_law
- High Performance Computing: Principles and Practices

---

**Fecha de Generación**: 26 de noviembre de 2025
**Versión**: 1.0
**Autor**: Análisis Automático de Benchmarks

