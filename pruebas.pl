:- encoding(utf8).

% pruebas propias del proyecto 2
% se corren con:  swipl -g run_tests -t halt pruebas.pl

:- consult(mundo_chiquito).
:- use_module(library(plunit)).

% usar_mazo(+Hechos)
% borra el catálogo, el mazo y la mano y mete los hechos de la lista.
% sirve para armar mazos chiquitos dentro de cada prueba sin crear archivos
usar_mazo(Hechos) :-
    retractall(mostro(_, _, _, _)),
    retractall(conjuro(_)),
    retractall(en_mazo(_, _)),
    retractall(en_mano(_)),
    maplist(assertz, Hechos).

:- begin_tests(esqueleto).

% los tres operadores tienen que quedar declarados tal cual el enunciado
test(operadores) :-
    current_op(900, fy, no),
    current_op(950, xfy, y),
    current_op(960, xfy, o).

% no liga más fuerte que y, y y más fuerte que o
test(precedencia_de_los_operadores) :-
    X = (nivel = 1 o nivel = 2 y no atributo = luz),
    X == o(nivel = 1, y(nivel = 2, no(atributo = luz))).

% usar_mazo reemplaza lo que había, no lo acumula
test(usar_mazo_reemplaza) :-
    usar_mazo([mostro(a, 1, luz, 0), en_mano(a)]),
    usar_mazo([mostro(b, 2, agua, 50)]),
    findall(N, mostro(N, _, _, _), Ns),
    Ns == [b],
    \+ en_mano(_).

:- end_tests(esqueleto).
