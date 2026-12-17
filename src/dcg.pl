:- encoding(utf8).

% consultas en español: leer_consulta/2

%! leer_consulta(+Texto, -Consulta)
%
% traduce un texto como "cartas con nivel 1 o nivel 2 y atributo luz" a un
% termino como cartas(nivel = 1 o (nivel = 2 y atributo = luz)). primero lo
% paso a una lista de palabras y despues la DCG reconoce esa lista entera.
% si el texto no es ninguna de las cinco consultas, falla
%
% el once es porque las reglas con dos clausulas (condicion, conjuncion...)
% dejan puntos de eleccion abiertos. la gramatica no es ambigua, cada texto
% tiene un solo arbol, asi que once no bota ninguna respuesta
leer_consulta(Texto, Consulta) :-
    palabras(Texto, Palabras),
    once(phrase(consulta(Consulta), Palabras)).

% palabras(+Texto, -Palabras)
% minusculas, separa por espacios, tabs y saltos y convierte cada palabra a
% numero o a atomo. como los separadores tambien van de relleno, varios
% espacios seguidos cuentan como uno
palabras(Texto, Palabras) :-
    string_lower(Texto, Minusculas),
    split_string(Minusculas, " \t\n\r", " \t\n\r", Partes),
    convertir_partes(Partes, Palabras).

% convertir_partes(+Partes, -Palabras)
% un texto vacio o puros espacios deja un "" y ese se bota
convertir_partes([], []).
convertir_partes([Parte | Partes], Palabras) :-
    (   Parte == ""
    ->  Palabras = Resto
    ;   convertir_parte(Parte, Palabra),
        Palabras = [Palabra | Resto]
    ),
    convertir_partes(Partes, Resto).

% convertir_parte(+Parte, -Palabra)
% "5" pasa a 5 y "luz" pasa a luz
convertir_parte(Parte, Palabra) :-
    (   number_string(Numero, Parte)
    ->  Palabra = Numero
    ;   atom_string(Palabra, Parte)
    ).

% las cinco consultas. cada una tiene sus palabras fijas al inicio
consulta(ternas(N)) -->
    [ternas, con], nombre(N).
consulta(puentes(X, Y)) -->
    [puentes, de], nombre(X), [a], nombre(Y).
consulta(cadena(X, Y)) -->
    [cadena, de], nombre(X), [a], nombre(Y).
consulta(cartas(C)) -->
    [cartas, con], condicion(C).
consulta(cuantas(C)) -->
    palabra_cuantas, [cartas, con], condicion(C).

% con o sin tilde
palabra_cuantas --> [cuantas].
palabra_cuantas --> ['cuántas'].

% la precedencia sale de tener una regla por nivel: condicion (o) usa
% conjuncion (y), que usa negacion (no), que usa simple. lo que esta mas abajo
% liga mas fuerte. la recursion va por la derecha, asi "a o b o c" queda
% a o (b o c), igual que el xfy de los operadores. por la izquierda
% (condicion --> condicion, [o], ...) se llamaria a si misma sin leer nada
condicion(A o B) --> conjuncion(A), [o], condicion(B).
condicion(A) --> conjuncion(A).

conjuncion(A y B) --> negacion(A), [y], conjuncion(B).
conjuncion(A) --> negacion(A).

% fy: se puede poner "no no nivel 1"
negacion(no A) --> [no], negacion(A).
negacion(A) --> simple(A).

% nivel 7, nivel mayor que 5, poder menor que 2000
simple(Car > V) --> caracteristica(Car), [mayor, que], valor(V).
simple(Car < V) --> caracteristica(Car), [menor, que], valor(V).
simple(Car = V) --> caracteristica(Car), valor(V).

caracteristica(nivel) --> [nivel].
caracteristica(atributo) --> [atributo].
caracteristica(poder) --> [poder].

% un valor es un numero o una palabra. no reviso que exista en el catalogo,
% eso le toca a cartas/2 (nivel mayor que luz se lee bien y da [])
valor(V) --> [V], { number(V) }.
valor(V) --> palabra(V).

nombre(N) --> palabra(N).

% una palabra que no sea de las de la gramatica, asi "cartas con atributo y"
% no se lee como atributo = y
palabra(P) --> [P], { atom(P), \+ reservada(P) }.

reservada(no).
reservada(y).
reservada(o).
reservada(mayor).
reservada(menor).
reservada(que).
