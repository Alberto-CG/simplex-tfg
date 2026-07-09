function [ind_bas, filas_faltantes] = BuscarVariablesBasicas(A)
 tol = 1e-8;
    [m,n] = size(A);
    ind_bas = zeros(1,m);

    for j = 1:n
        col = A(:,j);
        filas_uno = find(abs(col - 1) < tol);
        if length(filas_uno) == 1
            fila = filas_uno(1);
            col_rest = col;
            col_rest(fila) = 0;
            if all(abs(col_rest) < tol)
                if ind_bas(fila) == 0
                    ind_bas(fila) = j;
                endif
            endif
        endif
    endfor

    filas_faltantes = find(ind_bas == 0);
endfunction
