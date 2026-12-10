:- encoding(utf8).

% núcleo: compatibles/2, terna/3, mundo_chiquito/0 y puentes/3

%! compatibles(?A, ?B)
%
% A y B son mostros del catalogo y comparten exactamente una caracteristica
% (nivel, atributo o poder). se comparan por nombre, asi que un mostro nunca es
% compatible consigo mismo
compatibles(A, B) :-
    mostro(A, NivelA, AtributoA, PoderA),
    mostro(B, NivelB, AtributoB, PoderB),
    A \== B,
    coincide(NivelA, NivelB, C1),
    coincide(AtributoA, AtributoB, C2),
    coincide(PoderA, PoderB, C3),
    C1 + C2 + C3 =:= 1.

% coincide(+X, +Y, -C)
% C es 1 si X y Y son iguales y 0 si no. uso == para no unificar nada y que no
% reviente si en el mazo viene un valor raro
coincide(X, Y, C) :-
    (   X == Y
    ->  C = 1
    ;   C = 0
    ).

% en_el_mazo(?N)
% N tiene al menos una copia en el mazo. en_mazo(N, 0) o con copias que no son
% un entero no cuenta, esa carta en realidad no esta en el mazo
en_el_mazo(N) :-
    en_mazo(N, K),
    integer(K),
    K >= 1.

%! terna(?M, ?P, ?B)
%
% una jugada de mundo chiquito: M esta en la mano, P esta en el mazo y es
% compatible con M, B esta en el mazo y es compatible con P.
% - compatibles/2 ya exige que los tres sean mostros, por eso un conjuro nunca
%   entra en una terna aunque este en la mano o en el mazo
% - las copias: B puede ser M solo si M tambien esta en el mazo, y eso sale de
%   pedir que B este en el mazo. si M esta solo en la mano no hay terna(M, _, M)
% - puede dar la misma terna mas de una vez (en_mazo o en_mano repetidos, o un
%   nombre definido dos veces en el catalogo). los repetidos se quitan en
%   mundo_chiquito/0 y puentes/3
terna(M, P, B) :-
    en_mano(M),
    en_el_mazo(P),
    compatibles(M, P),
    en_el_mazo(B),
    compatibles(P, B).

%! mundo_chiquito
%
% imprime todas las ternas, una por linea, con los tres nombres separados por
% un espacio, sin repetidas y en orden lexicografico. si no hay ternas no
% imprime nada
mundo_chiquito :-
    findall(Linea, linea_de_terna(Linea), Lineas0),
    sort(Lineas0, Lineas),
    imprimir_lineas(Lineas).

% linea_de_terna(-Linea)
% arma el string "M P B" de una terna. ordeno los strings y no los terminos
% M-P-B porque lo que se pide es el orden de las lineas que se imprimen
linea_de_terna(Linea) :-
    terna(M, P, B),
    format(string(Linea), "~w ~w ~w", [M, P, B]).

% imprimir_lineas(+Lineas)
imprimir_lineas([]).
imprimir_lineas([Linea | Resto]) :-
    write(Linea),
    nl,
    imprimir_lineas(Resto).

%! puentes(+M, +B, -Ps)
%
% Ps son los mostros del mazo que sirven de puente entre M y B, ordenados y sin
% repetidos. tomo puente como en la jugada: P tal que terna(M, P, B), o sea que
% M tiene que estar en la mano y B en el mazo. si no hay ninguno da []
puentes(M, B, Ps) :-
    findall(P, terna(M, P, B), Ps0),
    sort(Ps0, Ps).
