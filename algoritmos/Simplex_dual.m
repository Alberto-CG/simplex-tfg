function [x_opt, z_opt, msg] = Simplex_dual(A, b, c, tipo)
    % Esta funcion resuelve problemas de programacion lineal de la forma
    % maximizar/minimizar c^T x
    % sujeto a   Ax=b
    %            x>=0
    % mediante el metodo del Simplex dual.
    %
    % REQUISITOS:
    % Para utilizar esta funcion es necesario introducir el problema en FORMA ESTANDAR.
    % En la matriz A debe aparecer la matriz identidad (correspondiente a las variables de holgura).
    % El vector de coeficientes de coste debe tener todas sus componentes positivas si es el problema es de minimo, y negativas si es de maximo.
    %
    % USO:
    %   [x_opt, z_opt, msg] = Simplex_dual(A, b, c, tipo)
    %
    % ENTRADAS:
    %   A    - Matriz de coeficientes de restriccion de tamaño (mxn). Esta matriz debe incluir las respectivas restricciones de las variables de decision y de holgura (obligatoriamente la identidad).
    %   b    - Vector columna de terminos independientes de longitud m.
    %   c    - Vector columna de costes de las variables de decision originales de longitud n.
    %   tipo - Cadena de texto: "max" para maximizar, "min" para minimizar.
    %
    % SALIDAS:
    %   x_opt       - Vector columna con la solucion optima primal.
    %   z_opt       - Valor por la funcion objetivo de la solucion optima.
    %   msg         - Mensaje indicando el estado de la solucion.
    %

    if(nargin < 4)
        error("Error: faltan argumentos. El formato correcto es Simplex_dual(A,b,c,tipo).");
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

    c_original = c(:); 

    [ind_bas, ~] = BuscarVariablesBasicas(A);

    if(tipo=="max")
        c = -c;
    endif

    if(any(c<0))
        error("Error: El vector de coeficientes de coste no tiene el signo correcto. Resolever por otro metodo");
    endif
    m = length(b);
    n = length(c);
    maxiter = 500;
    iter=0;
    disp("Aplicando el metodo Simplex dual:")
    while(iter<maxiter)
        ind_nobas = setdiff(1:n, ind_bas);

        % Matrices del Símplex
        B = A(:, ind_bas);
        N = A(:, ind_nobas);
        c_B = c(ind_bas);
        c_N = c(ind_nobas);


        y0 = B\b;                       
        lambda = ((B')\c_B(:))';        
        r_N = c_N' - lambda * N; 
        r_B = zeros(1, m);  
        
        B_inv_N = B\N;

        Tabla_A = zeros(m, n);
        Tabla_A(:, ind_bas) = eye(m);
        Tabla_A(:, ind_nobas) = B_inv_N; 
        

        fila_r = zeros(1, n);
        fila_r(ind_bas) = r_B;
        fila_r(ind_nobas) = r_N;
        
        menos_z = - (c_B' * y0); 

        % Tabla en forma de matriz
        T = [ Tabla_A,  y0 ; 
              fila_r, menos_z 
        ];


        Dibujar_tabla(T,ind_bas, iter);

        % Paso 1
        if(any(r_N<0))
            msg = ["No se puede determinar una solucion factible dual inicial. Es necesario probar con otro metodo."]
            x_opt = []; z_opt = [];
            return;
        endif
        if(all(y0 >= 0)) % Condicion de optimalidad
            x_opt = zeros(n,1);
            x_opt(ind_bas) = y0;
            
            z_opt = c_original' * x_opt; 
            msg = ["Hallada solucion optima en " num2str(iter) " iteraciones"];
            if(any(r_N==0))
                msg = [msg; "Nota: no hay unicidad de solucion primal."];
            endif
            if(any(y0)==0)
                msg = [msg; "Nota: la solucion es degenerada, luego may multiplicidad de soluciones duales."]
            endif
            
            lambda_opt = -lambda;
            if(tipo=="max")
                lambda_opt = lambda;
            endif

            disp(msg);
            disp("");
            disp("La solucion optima primal hallada es");
            for(i=1:length(x_opt))
                        printf("x_%d = %.4f\n", i, x_opt(i));
            endfor

            %disp("");
            %disp("La solucion optima dual hallada es");
            %for(i=1:length(lambda_opt))
            %            printf("lambda_%d = %.4f\n", i, lambda_opt(i));
            %endfor
            printf("\nSu valor por la funcion objetivo es z = %.4f\n", z_opt);

            return;
        end




        % Paso 2
        [~, p] = min(y0);
        fila_pivote = B_inv_N(p,:);
        printf("La variable basica (saliente) escogida es x_%d\n", ind_bas(p));

        % Paso 3
        if(all(fila_pivote >= 0))
            msg = "Problema sin solucion (dual no acotado)";
            x_opt = []; z_opt = [];
            return;
        end

        cocientes = -inf(1, length(ind_nobas));
        cocientes(fila_pivote < 0) = r_N(fila_pivote < 0) ./ fila_pivote(fila_pivote < 0);
        [~, i] = max(cocientes);
        

        q = ind_nobas(i);
        printf("La variable no basica (entrante) escogida es x_%d\n", q);
        % Paso 4
        ind_bas(p) = q;
        iter++;
    endwhile  

    msg = ["Se ha alcanzado el máximo de iteraciones: " num2str(maxiter)]
    x_opt = []; z_opt = [];
endfunction