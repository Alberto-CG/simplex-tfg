# Implementación del Método Simplex Primal y Dual (GNU Octave)
Este repositorio contiene los algoritmos y ejemplos prácticos empleados en mi Trabajo de Fin de Grado en Matemáticas por la Universidad de Granada (UGR) titulado "Programación Matemática".

El objetivo principal de estos códigos es la implementación en GNU Octave (compatible con MATLAB) de los algoritmos Simplex primal y dual para resolver problemas de programación lineal, permitiendo visualizar de forma detallada todo el proceso mediante la impresión de las tablas intermedias.

## Estructura del repositorio
El código está organizado de forma que los programas que ejecutan el desarrollo del método está separado de los casos prácticos analizados.

* **`algoritmos/`**: Contiene las funciones principales y auxiliares del método Simplex.
  * `Simplex.m`: Implementa el método Simplex primal, incluyendo la detección y aplicación automática del método de las Dos Fases.
  * `Simplex_dual.m`: Implementa el método Simplex dual.
  * `BuscarVariablesBasicas.m`: Función auxiliar para identificar automáticamente las variables básicas del problema, o la ausencia de ellas.
  * `Dibujar_tabla.m`: Función encargada de imprimir por la consola de comandos las tablas Simplex en cada iteración.
* **`ejemplos_Cap_4/`**: Contiene los scripts con los modelos y problemas reales aplicados en el Capítulo 4 del TFG.
  * `Caso1_Agricultura.m`: Modelo de optimización y maximización de beneficios en una explotación agrícola (resuelto mediante Simplex Primal / Dos Fases).
  * `Caso2_TJuegos.m`: Resolución de una estrategia óptima en un problema de Teoría de Juegos aplicada a la competencia de mercado entre dos empresas tecnológicas (resuelto mediante Simplex Dual).
* **`Resultados_de_consola/`**: Archivos de texto (`.txt`) con los resultados y las tablas intermedias detalladas tal y como los devuelve el programa con el fin de poder consultar las iteraciones de cada uno de los ejemplos sin necesidad de ejecutar los scripts.


## Requisitos y Ejecución

Los scripts y algoritmos de este proyecto deben ser ejecutados en el _software_ de cálculo numérico GNU Octave (de código abierto, [descarga disponible en su web](https://octave.org/)).

### Instrucciones de uso:
Para disponer de los archivos primero descarga o clona este repositorio en tu equipo:
   ```bash
   git clone [https://github.com/TU_USUARIO/Simplex-TFG.git](https://github.com/Alberto-CG/Simplex-TFG.git)
   ```
### 1. Uso de las funciones principales:

Para utilizar las funciones en un script, hay que guardarlo en la carpeta raíz del proyecto y antes de llamar a las funciones, escribir las líneas siguientes:
```
  ruta_actual = fileparts(mfilename("fullpath"));
  addpath(fullfile(ruta_actual, "..", "algoritmos"));
```
para que el script pueda llamar a las funciones que se encuentran en la otra carpeta sin problema. A continuación, ya se pueden aplicar los algoritmos:
1. Simplex primal: llamar a la función
```
  [x,z,msg,ind_bas] = Simplex(A, b, c, tipo);
```
donde
* Entradas
  * `A` -> Matriz de restricciones del problema en formato estándar.
  * `b` -> Vector columna de términos independientes del problema que deben ser no negativos.
  * `c` -> Vector columna de coeficientes de coste, los coeficientes que acompañan a las variables en la función lineal a optimizar (función objetivo).
  * `tipo`-> Cadena de caracteres que será `'max'` si es un problema de máximo, o `'min'` si es un problema de mínimo.
    * *Nota: el método Simplex implementado siempre resuelve problemas de mínimo, al introducir el parámetro `'max'` el programa hace automáticamente el cambio.*

* Salidas
  * `x` -> Vector columna con la solución óptima (en caso de haber soluciones múltiples solo devuelve la primera que se encuentra junto a una indicación).
  * `z` -> Valor óptimo de la función lineal objetivo.
  * `msg` -> Cadena de caracteres con la indicación del estado de la solución (si se ha hallado en un número de iteraciones, si el problema no está acotado, si hay soluciones degeneradas o múltiples)..
  * `ind_bas` -> Vector fila con los índices del vector `x` en los que se encuentran las variables básicas.

2. Simplex dual: llamar a la función
```
  [x,z,msg] = Simplex_dual(A, b, c, tipo);
```
donde
* Entradas
  * `A` -> Matriz de restricciones del problema en formato estándar.
  * `b` -> Vector columna de términos independientes del problema que deben ser no negativos.
  * `c` -> Vector columna de coeficientes de coste, los coeficientes que acompañan a las variables en la función lineal a optimizar (función objetivo).
  * `tipo`-> Cadena de caracteres que será `'max'` si es un problema de máximo, o `'min'` si es un problema de mínimo.
    * *Nota: el método Simplex implementado siempre resuelve problemas de mínimo, al introducir el parámetro `'max'` el programa hace automáticamente el cambio.*

* Salidas
  * `x` -> Vector columna con la solución óptima (en caso de haber soluciones múltiples solo devuelve la primera que se encuentra junto a una indicación).
  * `z` -> Valor óptimo de la función lineal objetivo.
  * `msg` -> Cadena de caracteres con la indicación del estado de la solución (si se ha hallado en un número de iteraciones, si el problema no está acotado, si hay soluciones degeneradas o múltiples)..

### 2. Ejecución de los scripts (EJEMPLOS):

En la carpeta `ejemplos_Cap_4/` se encuentan ejemplos de cómo utilizar las funciones principales explicadas en el apartado anterior, aplicadas a dos casos prácticos (la salida por consola que generan se encuentra en la subcarpeta `Resultados_de_consola/`). Para ejecutarlas:

1. Inicia GNU Octave y sitúa el directorio de trabajo en la carpeta raíz del proyecto.
2. Entra en la carpeta `ejemplos_Cap_4` y ejecuta el caso práctico que prefieras
```
  octave:1> Caso1_Agricultura
```
