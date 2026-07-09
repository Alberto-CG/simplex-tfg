function [x,z,msg,ind_bas] = Simplex(A,b,c,tipo)
    % Esta funcion resuelve problemas de programacion lineal de la forma
    % maximizar/minimizar c^T x
    % sujeto a   Ax=b
    %            x>=0
    % mediante el metodo del Simplex primal.
    %
    % REQUISITOS:
    % Para utilizar esta funcion es necesario introducir el problema en FORMA ESTANDAR.
    % El problema detecta si requiere emplear el metodo de las  Dos Fases y lo aplica si es necesario.
    % El vector de terminos independientes debe tener todas sus componentes positivas.
    %
    % USO:
    %   [x,z,msg,ind_bas] = Simplex(A,b,c,tipo)
    %
    % ENTRADAS:
    %   A    - Matriz de coeficientes de restriccion de tamaño (mxn). Esta matriz debe incluir las respectivas restricciones de las variables de decision y de holgura.
    %   b    - Vector columna de terminos independientes de longitud m.
    %   c    - Vector columna de costes de las variables de decision originales de longitud n.
    %   tipo - Cadena de texto: "max" para maximizar, "min" para minimizar.
    %
    % SALIDAS:
    %   x       - Vector columna con la solucion optima.
    %   z       - Valor por la funcion objetivo de la solucion optima.
    %   msg     - Mensaje indicando el estado de la solucion.
    %   ind_bas - Vector con los indices en los que se encuentran las variables basicas
    %

    if(nargin < 4)
        error("Error: faltan argumentos. El formato correcto es Simplex(A,b,c,tipo).");
    endif
    if(tipo != "max" && tipo != "min")
        error("Error: El argumento 'tipo' debe ser 'max' (para problemas de maximizacion) o 'min' (para problemas de minimizacion).");
    endif
    
    if(length(b) != size(A,1))
        error("La longitud del vector b tiene que coincidir con el numero de restricciones (%d)", size(A,1));
    endif
    if(length(c) != size(A,2))
        error("La longitud del vector c tiene que coincidir con el numero de variables (%d)", size(A,2));
    endif

    if(any(b<0))
        error("Error: El vector de terminos independientes debe tener todas sus componentes positivas. Multiplique por -1 la correspondiente ecuacion.");
    endif

    [ind_bas,filas] = BuscarVariablesBasicas(A);

    if(isempty(filas))
        [x,z,msg,ind_bas] = AlgoritmoSimplex(A,b,c,tipo,ind_bas, false);
    else
        disp("Calculando una tabla inicial por el método de las Dos Fases:");
        [x,z,msg,ind_bas] = DosFases(A,b,c,tipo);
    endif

endfunction




function [x,z,msg,ind_bas] = DosFases(A,b,c_original,tipo)

    [ind_bas,filas] = BuscarVariablesBasicas(A);

    [A1,c1,ind_bas] = AnadirArtificiales(A,zeros(size(c_original)),ind_bas,filas);

    disp("FASE I");

    [x1,z1,msg,ind_bas] = AlgoritmoSimplex(A1,b,c1,"min",ind_bas, true);


    if(z1>0)
        x=[];
        z=[];
        msg="El problema es infactible.";
        return;
    endif

    % Eliminamos las variables artificiales

    n_original = size(A, 2);
    B = A1(:, ind_bas);
    BA = B \ A; 

    fil_artif = find(ind_bas > n_original);

    for(i = fil_artif)
        pivotes_validos = (BA(i, :) != 0) & !ismember(1:n_original, ind_bas);
        

        columna_sustituta = find(pivotes_validos, 1);

        if(!isempty(columna_sustituta))
            ind_bas(i) = columna_sustituta;
        endif
        
    endfor

    disp("FASE II");

    [x,z,msg,ind_bas] = AlgoritmoSimplex(A,b,c_original,tipo,ind_bas, false);

endfunction

function [A2,c2,ind_bas] = AnadirArtificiales(A,c,ind_bas,filas)

    [m,n] = size(A);

    A2 = A;
    c2 = c;

    for(k=1:length(filas))

        e=zeros(m,1);

        e(filas(k))=1;

        A2=[A2 e];

        c2=[c2;1];

        ind_bas(filas(k))=size(A2,2);

    endfor

endfunction


function [x_opt,z_opt,msg,ind_bas] = AlgoritmoSimplex(A,b,c,tipo,ind_bas, df)

    c_original=c(:);

    m=length(b);

    n_var=size(A,2);

    maxiter=500;

    iter=0;

    if(tipo == "max")
        c_min = -c_original;
    else
        c_min = c_original;
    endif

    while(iter < maxiter)

            ind_nobas = setdiff(1:n_var, ind_bas);

            B = A(:, ind_bas);
            N = A(:, ind_nobas);
            c_B = c_min(ind_bas);
            c_N = c_min(ind_nobas);

            y0 = B\b;                       
            lambda = ((B')\c_B(:))';        
            r_N = c_N' - lambda * N; 
            r_B = zeros(1, m);  
            
            B_inv_N = B\N;

            Tabla_A = zeros(m, n_var);
            Tabla_A(:, ind_bas) = eye(m);
            Tabla_A(:, ind_nobas) = B_inv_N; 
            
            fila_r = zeros(1, n_var);
            fila_r(ind_bas) = r_B;
            fila_r(ind_nobas) = r_N;
            
            menos_z = - (c_B' * y0); 

            T = [ Tabla_A, y0 ; fila_r, menos_z ];
            Dibujar_tabla(T, ind_bas, iter);


            if(all(r_N >= 0)) % Condición de optimalidad 
                x_opt = zeros(n_var, 1);
                x_opt(ind_bas) = y0;
                z_opt = c_original' * x_opt; 
                msg = ["Hallada solucion optima en " num2str(iter) " iteraciones"];

                if(any((r_N) == 0))
                    msg = [msg ". Nota: no hay unicidad de solucion (óptimos alternativos)."];
                endif
                if(any(abs(y0) == 0))
                    msg = [msg;"Nota: la solucion es degenerada."];
                endif
                
                if(!df)
                    disp(msg);
                    disp("");
                    disp("La solucion optima hallada es:");
                    for(i=1:length(x_opt))
                        printf("x_%d = %.4f\n", i, x_opt(i));
                    endfor

                    printf("\nSu valor por la funcion objetivo es z = %.4f\n", z_opt);
                endif
                return;
            endif

            
            [~, pos] = min(r_N);
            q = ind_nobas(pos); 
            yq = B_inv_N(:, pos);
            printf("La variable no basica (entrante) escogida es x_%d\n", q);

            
            if(all(yq <= 0))
                msg = "Problema NO acotado";
                x_opt = []; z_opt = [];
                return;
            endif

            
            cocientes = inf(m, 1);
            indices_pos = find(yq > 0);
            cocientes(indices_pos) = y0(indices_pos) ./ yq(indices_pos);
            [~, i] = min(cocientes);
            printf("La variable basica (saliente) escogida es x_%d\n", ind_bas(i));
            
            ind_bas(i) = q;
            iter++;
        endwhile  

        msg = ["Se ha alcanzado el máximo de iteraciones: " num2str(maxiter)];
        x_opt = []; z_opt = [];
endfunction