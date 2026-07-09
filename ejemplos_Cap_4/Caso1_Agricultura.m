###########################################
########### CASO 1: AGRICULTURA ###########
###########################################
clc; clear all; more off;

% para poder acceder a las funciones
ruta_actual = fileparts(mfilename("fullpath"));
addpath(fullfile(ruta_actual, "..", "algoritmos"));


% En este script se inicializa las matrices del problema y se ejecuta el método Simplex para desarrollar el óptimo.

% Variables de decisión:
%       x_1 = Hectáreas (ha) dedicadas al cultivo de pepinos.
%       x_2 = Hectáreas (ha) dedicadas al cultivo de patatas.
%       x_3 = Hectáreas (ha) dedicadas al cultivo de cebollas.
%       x_4 = Hectáreas (ha) dedicadas al cultivo de tomates.
%

# Definición de las matrices y vectores

A = [
    1 1 1 1 1 0 0 0 0 0;
    4500 2200 1800 6000 0 1 0 0 0 0;
    1200 700 900 2100 0 0 1 0 0 0;
    1 0 0 0 0 0 0 1 0 0;
    0 1 0 0 0 0 0 0 -1 0;
    0 0 0 1 0 0 0 0 0 1
];

b = [10 42000 13000 2.5 1.5 3]';
c = [3200 2000 2800 5500 0 0 0 0 0 0]';


# Ejecución del algoritmo y mostrar resultados

[x,z,msg,ind_bas] = Simplex(A, b, c, "max");
