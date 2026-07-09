function Dibujar_tabla(T, ind_bas, iter)
    [fil, col] = size(T);
    m = fil - 1;
    n = col - 1;
    
    if(iter==0)
        disp("TABLA INICIAL");
    else
        printf("\nITERACION %d\n", iter);
    endif
    printf('                  ');
    for j = 1:n-1
        fprintf('%-8s    ', sprintf('x_%d', j));
    end
    fprintf('%-3s ', sprintf('x_%d',n));
    fprintf('  |      %-8s\n', 'b');
    ancho_linea = 11 + n * 12 + 14;
    fprintf('%s\n', repmat('-', 1, ancho_linea));

    for i = 1:m
        fprintf('%-8s  |', sprintf('x_%d', ind_bas(i)));
        for j = 1:n
            fprintf(' %10.2f ', T(i, j));
        endfor
        fprintf(' | %10.2f\n', T(i, n+1));
    endfor
    
    fprintf('%s\n', repmat('-', 1, ancho_linea));
    fprintf('%-8s  |', 'r_j');
    for j = 1:n
        fprintf(' %10.2f ', T(m+1, j));
    end
    fprintf(' | %10.2f\n', T(m+1, n+1));
    fprintf('%s\n\n', repmat('=', 1, ancho_linea));
endfunction