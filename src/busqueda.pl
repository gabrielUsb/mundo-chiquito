:- encoding(utf8).

% búsqueda: cadena_minima/3

%! cadena_minima(+X, +Y, -Cadena)
%
% Cadena es la lista mas corta de mostros del catalogo que va de X a Y, con cada
% par seguido compatible. usa todo el catalogo, no solo el mazo. se hace con
% busqueda en anchura, asi la primera cadena que llega a Y es la mas corta.
% si X no es un mostro o no hay camino, falla
cadena_minima(X, Y, Cadena) :-
    es_mostro(X),
    anchura([[X]], [X], Y, CaminoAlReves),
    reverse(CaminoAlReves, Cadena).

% es_mostro(+N)
% once porque si N esta dos veces en el catalogo daria dos respuestas
es_mostro(N) :-
    once(mostro(N, _, _, _)).

% anchura(+Cola, +Visitados, +Y, -Camino)
% Cola tiene caminos guardados al reves ([Actual, ..., X]), asi se extienden
% poniendo el vecino adelante. se saca el primero de la cola y los caminos
% nuevos van al final. si la cola se vacia no hay clausula y falla.
% Visitados son los nodos que ya entraron a la cola, se marcan al encolar y no
% al sacar, asi ningun nodo entra dos veces
anchura([Camino | Cola], Visitados, Y, Encontrado) :-
    Camino = [Actual | _],
    (   Actual == Y
    ->  Encontrado = Camino
    ;   vecinos_nuevos(Actual, Visitados, Vecinos),
        extender(Vecinos, Camino, Nuevos),
        append(Cola, Nuevos, ColaNueva),
        append(Visitados, Vecinos, VisitadosNuevos),
        anchura(ColaNueva, VisitadosNuevos, Y, Encontrado)
    ).

% vecinos_nuevos(+Actual, +Visitados, -Vecinos)
% los compatibles con Actual que todavia no entraron a la cola. sort/2 quita
% repetidos (nombres duplicados en el catalogo) y los deja en orden alfabetico,
% asi si hay varias cadenas minimas siempre sale la misma
vecinos_nuevos(Actual, Visitados, Vecinos) :-
    findall(V, (compatibles(Actual, V), \+ member(V, Visitados)), Lista),
    sort(Lista, Vecinos).

% extender(+Vecinos, +Camino, -Nuevos)
% un camino nuevo por cada vecino, con el vecino adelante
extender([], _, []).
extender([V | Vs], Camino, [[V | Camino] | Resto]) :-
    extender(Vs, Camino, Resto).
