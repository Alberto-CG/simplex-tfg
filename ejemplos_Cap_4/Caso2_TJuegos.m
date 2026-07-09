################################################
########### CASO 2: TEORÍA DE JUEGOS ###########
################################################
clc; clear all; more off;

% para poder acceder a las funciones
ruta_actual = fileparts(mfilename("fullpath"));
addpath(fullfile(ruta_actual, "..", "algoritmos"));

% En este script se inicializa las matrices del problema y se ejecuta el método Simplex dual para desarrollar el óptimo.

% Variables de decisión:
%       x_1 = Probabilidad asociada a la estrategia del precio.
%       x_2 = Probabilidad asociada a la estrategia del marketing.
%       x_3 = Probabilidad asociada a la estrategia de la calidad.
%

# Definición de las matrices y vectores

A = [
    -6 -2 -5;
    -1 -9 -2;
    -4 -3 -6
];

A = [A eye(3)]; % Añadimos la identidad de las holguras directamente

b = -ones(3,1);
c = [ones(3,1); zeros(3,1)];


# Ejecución del algoritmo y mostrar resultados

[y, z, msg] = Simplex_dual(A, b, c, "min");

# Calculamos los cambios de variable
disp("");
disp("Mostramos los resultados que buscamos");
v_mod = 1/z;
x = v_mod*y;
x = x(1:3)
v = v_mod-4