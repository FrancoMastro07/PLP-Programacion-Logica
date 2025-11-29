

% Ejercicio 1
matrizElems(C, M) :- length(M, C).   
matriz(F, C, M) :- length(M, F), maplist(matrizElems(C), M).      %CORREGIDO

% Ejercicio 2
replicar(X, N, L) :- length(L, N), maplist(=(X), L).  %CORREGIDO

% Ejercicio 3
armarColumna([],_, _, _).
armarColumna([M|MS], MT, IndiceF, IndiceC) :- nth0(IndiceF, M, X1), nth0(IndiceC, MT, X1), IndiceCN is IndiceC+1, armarColumna(MS, MT, IndiceF, IndiceCN). %como el indice de las filas de la transpuesta coindice con el de las columnas de la matriz original, 
														                                                           %podemos iterar ahora por dentro de cada columna de la transpuesta y la original, y declarar en que indice de la columna se va a copiar cada valor

armarMatriz(_, [], FilasT, FilasT).
armarMatriz(M, [MT|MTS], Indice, FilasT) :- armarColumna(M, MT, Indice, 0), IndiceN is Indice+1, armarMatriz(M, MTS, IndiceN, FilasT). %iteramos por todas las filas, usando armarColumna para declarar como se arman las columnas de la transpuesta, 
																																		%y le enviamos el 0 para poder iterar dentro de cada columna

transponer(M, MT) :- matriz(Filas, Columnas, M), matriz(Columnas, Filas, MT), armarMatriz(M, MT, 0, Columnas). %CORREGIDO: a armarMatriz le enviamos la cantidad de filas de la matriz transpuesta (columnas de la original), y el 0 para que puede iterar por toda la fila

% Predicado dado armarNono/3
armarNono(RF, RC, nono(M, RS)) :-
	length(RF, F),
	length(RC, C),
	matriz(F, C, M),
	transponer(M, Mt),
	zipR(RF, M, RSFilas),
	zipR(RC, Mt, RSColumnas),
	append(RSFilas, RSColumnas, RS).

zipR([], [], []).
zipR([R|RT], [L|LT], [r(R,L)|T]) :- zipR(RT, LT, T).

% Ejercicio 4
pintar(L, C, R1) :- replicar('x', C, R2), append(R2, R1, L).   %CORREGIDO: replicas x la cantidad de veces que te deje C, declarando que la lista resultante R2 se concatena con R1 para formar L

crearEspacio(L, RL) :- length(L, N), between(0, N, X), replicar('o', X, R), append(R, RL, L).  %generas un numero entre 0 y la longitud de la lista, replicas los espacios, y el resultado es la primer sublista de la lista, todo para crear los posibles espacios que pueden ir antes de una restriccion
 
crearFila([], R, L) :- crearEspacio(L, L1), pintar(L1, R, L2), replicar('o', _, L2).     %en el caso base creamos el espacio, definimos las x y replicamos las 'o' para el espacio que queda   
crearFila([R2|RS], R, L) :- crearEspacio(L, L1), pintar(L1, R, L2), append(['o'], L3, L2), crearFila(RS, R2, L3).     %con una o mas de una restriccion, creamos el espacio, definimos las x, añadimimos un espacio 'o' y seguimos con el resto de restricciones

pintadasValidas(r([], L)) :- length(L, N), replicar('o', N, L).      %sin restricciones solo pintamos 'o'
pintadasValidas(r([R|RS], L)) :- crearFila(RS, R, L).           %CORREGIDO

% Ejercicio 5
resolverNaive(nono(_, RS)) :- maplist(pintadasValidas, RS).    %CORREGIDO

% Ejercicio 6
todasLasSoluciones(r(R, L), LSol) :- findall(L, pintadasValidas(r(R, L)), LSol).  %tenemos en LSol todas las soluciones posibles de aplicar pintadasValidas a la restriccion

combinaciones([S], S).
combinaciones([S1,S2|SS], RESF) :- maplist(combinarCelda, S1, S2, S3), combinaciones([S3|SS], RESF).   %CORREGIDO: agarramos dos soluciones y usamos combinarCelda para las dos, el resultado se lo aplicamos a las soluciones que restan, si no quedan soluciones significa que es la valida

pintarObligatorias(r(R, L)) :- todasLasSoluciones(r(R, L), LSol), combinaciones(LSol, L).   %CORREGIDO

% Predicado dado combinarCelda/3
combinarCelda(A, B, _) :- var(A), var(B).
combinarCelda(A, B, _) :- nonvar(A), var(B).
combinarCelda(A, B, _) :- var(A), nonvar(B).
combinarCelda(A, B, A) :- nonvar(A), nonvar(B), A = B.
combinarCelda(A, B, _) :- nonvar(A), nonvar(B), A \== B.

% Ejercicio 7
deducir1Pasada(nono(_,RS)) :- maplist(pintarObligatorias, RS).     %CORREGIDO, basta con pintar las celdas obligatorias, para cada restriccion

% Predicado dado
cantidadVariablesLibres(T, N) :- term_variables(T, LV), length(LV, N).

% Predicado dado
deducirVariasPasadas(NN) :-
	NN = nono(M,_),
	cantidadVariablesLibres(M, VI), % VI = cantidad de celdas sin instanciar en M en este punto
	deducir1Pasada(NN),
	cantidadVariablesLibres(M, VF), % VF = cantidad de celdas sin instanciar en M en este punto
	deducirVariasPasadasCont(NN, VI, VF).

% Predicado dado
deducirVariasPasadasCont(_, A, A). % Si VI = VF entonces no hubo más cambios y frenamos.
deducirVariasPasadasCont(NN, A, B) :- A =\= B, deducirVariasPasadas(NN).

% Ejercicio 8
restriccionConMenosLibres(NN, RML) :-               %usamos el member para que revise todas las restricciónes dentro de NN y el not para verificar lo siguiente para cada R: 
	NN = nono(_, RS),                               %"No existe otra restricción RML2 (distinta a RML) que pertenezca a RS tal que la cantidad de variables"
	member(RML, RS),                                %libres N2 de RML2 sea mayor que 0 y menor a N"
	cantidadVariablesLibres(RML, N),
	N > 0,
	not((member(RML2, RS), RML2 \= RML, (cantidadVariablesLibres(RML2, N2), N2 > 0, N2 < N))). 

% Ejercicio 9
restriccionesAfectadas(nono(M, RS), R, RAfectadas) :-          %dada una R devuelve RF o RC dependendo si R afecta a las filas o a las columnas
	length(M, N),
	length(RF, N),
	append(RF, RC, RS),
	member(R, RF),               %si es una fila, afecta a las columnas
	RAfectadas = RC.

restriccionesAfectadas(nono(M, RS), R, RAfectadas) :-
	length(M, N),
	length(RF, N),
	append(RF, RC, RS),
	member(R, RC),              %si es una columna, afecta a las filas
	RAfectadas = RF.

restrTieneSol(R) :- pintadasValidas(R), !.        %devuelve True si R tiene por lo menos una pintada válida

comprobarConsistencia(nono(M, RS), R) :-              %devuelve True si todas las restricciones afectadas por R tienen al menos una solución posible
    restriccionesAfectadas(nono(M, RS), R, RAfectadas),
	not((member(R2, RAfectadas), not(restrTieneSol(R2)))). %"No existe R2 que pertenezca a RAfectadas tal que R2 no tenga solución"

resolverDeduciendoAux(NN) :-                  %resuelve el NN.
	deducirVariasPasadas(NN),              %caso base: NN no tiene celdas no instanciadas
	cantidadVariablesLibres(NN, N),
	N = 0.

resolverDeduciendoAux(NN) :-         %caso recursivo: Se elije una RML. Después de confirmar su viabilidad, se unifica al NN y se vuelve a resolver
	NN = nono(_, _),
	deducirVariasPasadas(NN), 
	cantidadVariablesLibres(NN, N),
	N \= 0,
	restriccionConMenosLibres(NN, RML), !,
	RML = (r(Restr, Celdas)),
	pintadasValidas(r(Restr, Celdas)),
	comprobarConsistencia(NN, RML),
	deducirVariasPasadas(NN),
	resolverDeduciendoAux(NN).

resolverDeduciendo(NN) :- setof(NN, resolverDeduciendoAux(NN), Soluciones), member(NN, Soluciones).  %elimina las soluciones repetidas.

% Ejercicio 10
solucionUnica(NN) :- findall(_, resolverDeduciendo(NN), LSol), length(LSol, 1).  %si la longitud de LSol es 1 sabemos que la solucion es unica

% Ejercicio 11
tam(N, (F, C)) :- nn(N, nono(M, _)), matriz(F, C, M).

%para indicar el tamaño del nonograma se define el predicado: tam(N, (F, C)) :- nn(N, nono(M, _)), matriz(F, C, M).
%para verificar si el nonograma N tiene solución unica usamos esta query:  nn(N, NN), solucionUnica(NN).
esDeducible(N) :- nn(N, NN), deducirVariasPasadas(NN),cantidadVariablesLibres(NN, 0).     %Creamos este predicado para verificar si es deducible sin backtracking

%Tabla
%N          Tamaño          ¿Tiene solucion unica?       ¿Es deducible sin backtracking?
%0           2 x 3                     Si                              Si
%1           5 x 5                     Si                              Si
%2           5 x 5                     Si                              Si
%3           10 x 10                   Si                              Si
%4           5 x 5                     Si                              Si
%5           5 x 5                     Si                              No
%6           5 x 5                     Si                              Si
%7           10 x 10                   Si                              Si
%8           10 x 10                   Si                              Si
%9           5 x 5                     Si                              Si
%10          5 x 5                     No                              No
%11          10 x 10                   Si                              Si
%12          15 x 15                   Si                              Si
%13          11 x 5                    Si                              No
%14          4 x 4                     Si                              No

%si después de aplicar solo deducción quedan 0 variables libres entonces, se resolvió completamente con deducción pura y decimos que es deducible sin backtracking 
%si después de aplicar solo deducción quedan variables libres entonces, necesita probar opciones con backtracking por lo tanto NO es deducible sin backtracking


% Ejercicio 12 Reversibilidad: Concretamente analizar si replicar(+Elem,-N,-Lista) funciona correctamente. 
% Nombramos al segundo argumento de replicar como N. En nuestra implementación de replicar, usamos el predicado "reversible" length(L, N), siendo N el segundo parametro de replicar y L el tercero, el cual no nos genera problemas de reversibilidad, ya que N va a ser deducida apartir de L usando length.
% Si L está instanciada, N representa su longitud.
% Si L no está instancida, se buscarán todos los resultados posibles tales que, N sea su longitud. Teniendo N un dominio desde 0 hasta +infinito, teniendo en cuenta que N no esta instanciado.
% Por otro lado tambien usamos maplist(=(Elem), Lista), el cual unifica cada elemento de la lista pasada como tercer parametro de replicar, con el primer parametro de replicar. En este caso, no modifica la reversibilidad del segundo parametro ya que maplist solo modifica la forma de Lista, y no utiliza directamente el parametro N. 

%probamos el predicado replicar solo instanciando Elem

%?- replicar(x,Long,Lista).
%Long = 0,
%Lista = [] ;
%Long = 1,
%Lista = [x] ;
%Long = 2,
%Lista = [x, x] ;
%Long = 3,
%Lista = [x, x, x] ;
%Long = 4,
%Lista = [x, x, x, x] ;
%  		.
%  		.
%  		.

%probamos con Long sin instanciar y Lista instanciada

%?- replicar(x, Long, [x,x,x]).
%Long = 3.

%probamos con Long instanciada y Lista sin instanciar

%?- replicar(x, 3, Lista).
%Lista = [x, x, x].

%probamos con Long instanciada y Lista instanciada

%?- replicar(x, 3, [x,x,x]).
%true.


%como observamos, funciona correctamente, nos brinda todas las posibles listas con todas las longitudes respectivas.
%no es necesario probar con Elem instanciado o sin instanciar, ya que de las dos maneras va a aparecer en la lista.
%Habiendo analizado nuestro codigo y las consultas respectivas, podemos concluir que nuestra implementación de replicar es reversible en el segundo argumento.

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%                              %
%    Ejemplos de nonogramas    %
%        NO MODIFICAR          %
%    pero se pueden agregar    %
%                              %
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

% Fáciles
nn(0, NN) :- armarNono([[1],[2]],[[],[2],[1]], NN).
nn(1, NN) :- armarNono([[4],[2,1],[2,1],[1,1],[1]],[[4],[3],[1],[2],[3]], NN).
nn(2, NN) :- armarNono([[4],[3,1],[1,1],[1],[1,1]],[[4],[2],[2],[1],[3,1]], NN).
nn(3, NN) :- armarNono([[2,1],[4],[3,1],[3],[3,3],[2,1],[2,1],[4],[4,4],[4,2]], [[1,2,1],[1,1,2,2],[2,3],[1,3,3],[1,1,1,1],[2,1,1],[1,1,2],[2,1,1,2],[1,1,1],[1]], NN).
nn(4, NN) :- armarNono([[1, 1], [5], [5], [3], [1]], [[2], [4], [4], [4], [2]], NN).
nn(5, NN) :- armarNono([[], [1, 1], [], [1, 1], [3]], [[1], [1, 1], [1], [1, 1], [1]], NN).
nn(6, NN) :- armarNono([[5], [1], [1], [1], [5]], [[1, 1], [2, 2], [1, 1, 1], [1, 1], [1, 1]], NN).
nn(7, NN) :- armarNono([[1, 1], [4], [1, 3, 1], [5, 1], [3, 2], [4, 2], [5, 1], [6, 1], [2, 3, 2], [2, 6]], [[2, 1], [1, 2, 3], [9], [7, 1], [4, 5], [5], [4], [2, 1], [1, 2, 2], [4]], NN).
nn(8, NN) :- armarNono([[5], [1, 1], [1, 1, 1], [5], [7], [8, 1], [1, 8], [1, 7], [2, 5], [7]], [[4], [2, 2, 2], [1, 4, 1], [1, 5, 1], [1, 8], [1, 7], [1, 7], [2, 6], [3], [3]], NN).
nn(9, NN) :- armarNono([[4], [1, 3], [2, 2], [1, 1, 1], [3]], [[3], [1, 1, 1], [2, 2], [3, 1], [4]], NN).
nn(10, NN) :- armarNono([[1], [1], [1], [1, 1], [1, 1]], [[1, 1], [1, 1], [1], [1], [ 1]], NN).
nn(11, NN) :- armarNono([[1, 1, 1, 1], [3, 3], [1, 1], [1, 1, 1, 1], [8], [6], [10], [6], [2, 4, 2], [1, 1]], [[2, 1, 2], [4, 1, 1], [2, 4], [6], [5], [5], [6], [2, 4], [4, 1, 1], [2, 1, 2]], NN).
nn(12, NN) :- armarNono([[9], [1, 1, 1, 1], [10], [2, 1, 1], [1, 1, 1, 1], [1, 10], [1, 1, 1], [1, 1, 1], [1, 1, 1, 1, 1], [1, 9], [1, 2, 1, 1, 2], [2, 1, 1, 1, 1], [2, 1, 3, 1], [3, 1], [10]], [[], [9], [2, 2], [3, 1, 2], [1, 2, 1, 2], [3, 11], [1, 1, 1, 2, 1], [1, 1, 1, 1, 1, 1], [3, 1, 3, 1, 1], [1, 1, 1, 1, 1, 1], [1, 1, 1, 3, 1, 1], [3, 1, 1, 1, 1], [1, 1, 2, 1], [11], []], NN).
nn(13, NN) :- armarNono([[2], [1,1], [1,1], [1,1], [1], [], [2], [1,1], [1,1], [1,1], [1]], [[1], [1,3], [3,1,1], [1,1,3], [3]], NN).
nn(14, NN) :- armarNono([[1,1], [1,1], [1,1], [2]], [[2], [1,1], [1,1], [1,1]], NN).

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%                              %
%    Predicados auxiliares     %
%        NO MODIFICAR          %
%                              %
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

%! completar(+S)
%
% Indica que se debe completar el predicado. Siempre falla.
completar(S) :- write("COMPLETAR: "), write(S), nl, fail.

%! mostrarNono(+NN)
%
% Muestra una estructura nono(...) en pantalla
% Las celdas x (pintadas) se muestran como ██.
% Las o (no pintasdas) se muestran como ░░.
% Las no instanciadas se muestran como ¿?.
mostrarNono(nono(M,_)) :- mostrarMatriz(M).

%! mostrarMatriz(+M)
%
% Muestra una matriz. Solo funciona si las celdas
% son valores x, o, o no instanciados.
mostrarMatriz(M) :-
	M = [F|_], length(F, Cols),
	mostrarBorde('╔',Cols,'╗'),
	maplist(mostrarFila, M),
	mostrarBorde('╚',Cols,'╝').

mostrarBorde(I,N,F) :-
	write(I),
	stringRepeat('══', N, S),
	write(S),
	write(F),
	nl.

stringRepeat(_, 0, '').
stringRepeat(Str, N, R) :- N > 0, Nm1 is N - 1, stringRepeat(Str, Nm1, Rm1), string_concat(Str, Rm1, R).

%! mostrarFila(+M)
%
% Muestra una lista (fila o columna). Solo funciona si las celdas
% son valores x, o, o no instanciados.
mostrarFila(Fila) :-
	write('║'),
	maplist(mostrarCelda, Fila),
	write('║'),
	nl.

mostrarCelda(C) :- nonvar(C), C = x, write('██').
mostrarCelda(C) :- nonvar(C), C = o, write('░░').
mostrarCelda(C) :- var(C), write('¿?').

