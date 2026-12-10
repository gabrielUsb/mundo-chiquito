:- encoding(utf8).

% pruebas propias del proyecto 2
% se corren con:  swipl -g run_tests -t halt pruebas.pl

:- consult(mundo_chiquito).
:- use_module(library(plunit)).

% usar_mazo(+Hechos)
% borra el catalogo, el mazo y la mano y mete los hechos de la lista.
% sirve para armar mazos chiquitos dentro de cada prueba sin crear archivos
usar_mazo(Hechos) :-
    retractall(mostro(_, _, _, _)),
    retractall(conjuro(_)),
    retractall(en_mazo(_, _)),
    retractall(en_mano(_)),
    maplist(assertz, Hechos).

% base_actual(-Hechos)
% todos los hechos del catalogo, el mazo y la mano, en el orden en que estan.
% sirve para comparar la base antes y despues de cargar algo
base_actual(Hechos) :-
    findall(mostro(N, V, A, P), mostro(N, V, A, P), Mostros),
    findall(conjuro(N), conjuro(N), Conjuros),
    findall(en_mazo(N, K), en_mazo(N, K), Mazo),
    findall(en_mano(N), en_mano(N), Mano),
    append([Mostros, Conjuros, Mazo, Mano], Hechos).

% archivo_temporal(+Texto, -Ruta)
% escribe Texto en un archivo temporal, para probar cargar_mazo con archivos
% hechos a mano
archivo_temporal(Texto, Ruta) :-
    tmp_file_stream(Ruta, Salida, [encoding(utf8)]),
    write(Salida, Texto),
    close(Salida).

:- begin_tests(esqueleto).

% los tres operadores tienen que quedar declarados tal cual el enunciado
test(operadores) :-
    current_op(900, fy, no),
    current_op(950, xfy, y),
    current_op(960, xfy, o).

% no liga mas fuerte que y, y y mas fuerte que o
test(precedencia_de_los_operadores) :-
    X = (nivel = 1 o nivel = 2 y no atributo = luz),
    X == o(nivel = 1, y(nivel = 2, no(atributo = luz))).

% usar_mazo reemplaza lo que habia, no lo acumula
test(usar_mazo_reemplaza) :-
    usar_mazo([mostro(a, 1, luz, 0), en_mano(a)]),
    usar_mazo([mostro(b, 2, agua, 50)]),
    findall(N, mostro(N, _, _, _), Ns),
    Ns == [b],
    \+ en_mano(_).

:- end_tests(esqueleto).

:- begin_tests(cargar_mazo).

% cargar dos veces el mismo archivo deja lo mismo, no acumula
test(no_acumula) :-
    cargar_mazo('mazos/mitakihara.pl'),
    base_actual(Antes),
    cargar_mazo('mazos/mitakihara.pl'),
    base_actual(Despues),
    Antes == Despues.

% lo que habia antes de cargar desaparece
test(reemplaza_lo_anterior) :-
    usar_mazo([mostro(intruso, 1, luz, 0), en_mano(intruso)]),
    cargar_mazo('mazos/mitakihara.pl'),
    \+ mostro(intruso, _, _, _),
    \+ en_mano(intruso).

% un mazo con valores invalidos se carga igual, tal cual y en el mismo orden
test(carga_el_mazo_invalido_tal_cual) :-
    cargar_mazo('mazos/invalido_validacion.pl'),
    mostro(walpurgis, 13, oscuridad, 4000),
    en_mazo(kyubey, 4),
    findall(K, en_mazo(mami, K), Ks),
    Ks == [2, 1],
    findall(V, mostro(madoka, V, _, _), Niveles),
    Niveles == [8, 1].

% los nombres con tilde llegan bien (el archivo se lee en utf8)
test(nombres_con_tilde) :-
    cargar_mazo('mazos/mitakihara.pl'),
    conjuro('semilla_de_aflicción'),
    en_mazo('semilla_de_aflicción', 2).

% directivas, reglas, otros predicados y variables sueltas se ignoran
test(ignora_lo_que_no_es_del_mazo) :-
    archivo_temporal(":- encoding(utf8).\nfoo(bar).\n_.\nmostro(a, 1, luz, 0) :- true.\nmostro(b, 2, agua, 50).\n", Ruta),
    cargar_mazo(Ruta),
    base_actual(Base),
    Base == [mostro(b, 2, agua, 50)],
    \+ current_predicate(foo/1).

% si el archivo no existe da error y no borra lo que habia
test(archivo_que_no_existe) :-
    usar_mazo([mostro(a, 1, luz, 0)]),
    catch(cargar_mazo('mazos/no_existe.pl'), error(existence_error(_, _), _), true),
    base_actual(Base),
    Base == [mostro(a, 1, luz, 0)].

:- end_tests(cargar_mazo).
