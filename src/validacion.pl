:- encoding(utf8).

% validación: errores_mazo/1 y mazo_valido/0

%! errores_mazo(-Es)
%
% Es son todos los errores del catalogo, el mazo y la mano, ordenados con sort/2.
% findall y no setof porque con un mazo valido tiene que dar [] y no fallar.
% sort/2 tambien quita los repetidos, por ejemplo duplicada(madoka) sale una vez
% por cada definicion de madoka
errores_mazo(Es) :-
    findall(E, error_mazo(E), Lista),
    sort(Lista, Es).

%! mazo_valido
%
% el catalogo, el mazo y la mano no tienen ningun error
mazo_valido :-
    errores_mazo([]).

% error_mazo(-E)
% una clausula por cada tipo de error. todas buscan primero el hecho (eso liga
% el nombre y el valor) y despues revisan con \+, asi la negacion nunca se
% hace sobre algo sin ligar
error_mazo(copias_invalidas(N, K)) :-
    en_mazo(N, K),
    \+ copias_validas(K).
error_mazo(repetida_en_mazo(N)) :-
    en_mazo(N, _),
    veces_en_mazo(N, Veces),
    Veces >= 2.
error_mazo(desconocida(N)) :-
    nombrada(N),
    \+ en_catalogo(N).
error_mazo(mano_no_mostro(N)) :-
    en_mano(N),
    conjuro(N).
error_mazo(duplicada(N)) :-
    en_catalogo(N),
    veces_en_catalogo(N, Veces),
    Veces >= 2.
error_mazo(nivel_invalido(N, V)) :-
    mostro(N, V, _, _),
    \+ nivel_valido(V).
error_mazo(poder_invalido(N, V)) :-
    mostro(N, _, _, V),
    \+ poder_valido(V).
error_mazo(atributo_invalido(N, V)) :-
    mostro(N, _, V, _),
    \+ atributo_valido(V).

% los chequeos de valores. todos preguntan el tipo antes de comparar: con un
% valor como siete, K >= 1 lanza una excepcion, y con una variable member/2 la
% liga y el \+ de arriba no reportaria nada

% copias_validas(+K)
copias_validas(K) :-
    integer(K),
    K >= 1,
    K =< 3.

% nivel_valido(+V)
nivel_valido(V) :-
    integer(V),
    V >= 1,
    V =< 12.

% poder_valido(+V)
% entero no negativo y multiplo de 50
poder_valido(V) :-
    integer(V),
    V >= 0,
    V mod 50 =:= 0.

% atributo_valido(+V)
atributo_valido(V) :-
    atom(V),
    member(V, [agua, fuego, viento, tierra, luz, oscuridad, divino]).

% en_catalogo(?N)
% N es una carta del catalogo. da una solucion por cada definicion, asi que un
% nombre definido dos veces sale dos veces
en_catalogo(N) :-
    mostro(N, _, _, _).
en_catalogo(N) :-
    conjuro(N).

% nombrada(?N)
% N aparece en el mazo o en la mano
nombrada(N) :-
    en_mazo(N, _).
nombrada(N) :-
    en_mano(N).

% veces_en_mazo(+N, -Veces)
% cuantos hechos en_mazo hay para la carta N
veces_en_mazo(N, Veces) :-
    findall(K, en_mazo(N, K), Ks),
    length(Ks, Veces).

% veces_en_catalogo(+N, -Veces)
% cuantas veces esta definida N en el catalogo, contando mostros y conjuros
veces_en_catalogo(N, Veces) :-
    findall(N, en_catalogo(N), Ns),
    length(Ns, Veces).
