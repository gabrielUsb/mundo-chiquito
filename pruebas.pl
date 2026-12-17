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

% salida_de_mundo_chiquito(-Lineas)
% corre mundo_chiquito y devuelve lo que imprimio, una linea por elemento
% (el ultimo \n deja un "" al final, por eso se quitan los vacios)
salida_de_mundo_chiquito(Lineas) :-
    with_output_to(string(Salida), mundo_chiquito),
    split_string(Salida, "\n", "", Partes),
    exclude(==(""), Partes, Lineas).

% el mazo del ejemplo del enunciado: uno, dos y tres en la mano y en el mazo
mazo_del_enunciado([
    mostro(uno, 5, luz, 2100),
    mostro(dos, 7, luz, 2400),
    mostro(tres, 7, viento, 2500),
    en_mazo(uno, 1), en_mazo(dos, 1), en_mazo(tres, 1),
    en_mano(uno), en_mano(dos), en_mano(tres)
]).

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

:- begin_tests(nucleo).

% con el mazo del enunciado salen exactamente sus seis lineas, en ese orden
test(salida_del_enunciado) :-
    mazo_del_enunciado(Mazo),
    usar_mazo(Mazo),
    salida_de_mundo_chiquito(Lineas),
    Lineas == ["dos tres dos", "dos uno dos", "tres dos tres",
               "tres dos uno", "uno dos tres", "uno dos uno"].

% M en la mano pero no en el mazo: no se puede buscar otra copia de M
test(sin_copia_en_el_mazo, fail) :-
    usar_mazo([mostro(a, 5, luz, 100), mostro(b, 5, agua, 200),
               en_mano(a), en_mazo(b, 1)]),
    terna(a, _, a).

% M en la mano y tambien en el mazo: ahi si sale terna(M, _, M)
test(con_copia_en_el_mazo, [nondet]) :-
    usar_mazo([mostro(a, 5, luz, 100), mostro(b, 5, agua, 200),
               en_mano(a), en_mazo(a, 1), en_mazo(b, 1)]),
    terna(a, b, a).

% un conjuro nunca entra en una terna, aunque este en la mano y en el mazo
test(conjuro_fuera_de_las_ternas) :-
    mazo_del_enunciado(Mazo),
    usar_mazo([conjuro(c), en_mano(c), en_mazo(c, 3) | Mazo]),
    findall(M-P-B, terna(M, P, B), Ternas),
    Ternas \== [],
    \+ member(c-_-_, Ternas),
    \+ member(_-c-_, Ternas),
    \+ member(_-_-c, Ternas).

% exactamente una caracteristica: ni 0, ni 2, ni 3, ni consigo mismo
test(compatibles_exactamente_una) :-
    usar_mazo([mostro(a, 5, luz, 100),
               mostro(cero, 6, agua, 200),
               mostro(dos, 5, luz, 300),
               mostro(tres, 5, luz, 100),
               mostro(una, 7, luz, 400)]),
    \+ compatibles(a, cero),
    \+ compatibles(a, dos),
    \+ compatibles(a, tres),
    \+ compatibles(a, a),
    compatibles(a, una),
    compatibles(una, a).

% un nombre definido dos veces en el catalogo tampoco es compatible consigo
% mismo, aunque sus dos versiones compartan una caracteristica
test(duplicada_no_es_compatible_consigo_misma, fail) :-
    usar_mazo([mostro(madoka, 8, luz, 2500), mostro(madoka, 1, luz, 9000)]),
    compatibles(madoka, madoka).

% en_mano o en_mazo repetidos no repiten lineas
test(sin_lineas_repetidas) :-
    mazo_del_enunciado(Mazo),
    usar_mazo([en_mano(uno), en_mazo(dos, 2) | Mazo]),
    salida_de_mundo_chiquito(Lineas),
    sort(Lineas, Unicas),
    Lineas == Unicas,
    length(Lineas, 6).

% una carta con 0 copias no esta en el mazo, no sirve de puente ni se busca
test(cero_copias_no_cuenta) :-
    usar_mazo([mostro(uno, 5, luz, 2100), mostro(dos, 7, luz, 2400),
               mostro(tres, 7, viento, 2500),
               en_mazo(uno, 1), en_mazo(dos, 0), en_mazo(tres, 1),
               en_mano(uno), en_mano(dos), en_mano(tres)]),
    \+ terna(_, dos, _),
    \+ terna(_, _, dos).

% sin ternas: mundo_chiquito no imprime nada y puentes da []
test(sin_ternas) :-
    usar_mazo([mostro(a, 5, luz, 100), mostro(b, 6, agua, 200),
               en_mano(a), en_mazo(b, 1)]),
    salida_de_mundo_chiquito(Lineas),
    Lineas == [],
    puentes(a, b, Ps),
    Ps == [].

% puentes ordenados y sin repetidos aunque el puente este dos veces en el mazo
test(puentes_sin_repetidos) :-
    mazo_del_enunciado(Mazo),
    usar_mazo([en_mazo(dos, 2) | Mazo]),
    puentes(uno, tres, Ps),
    Ps == [dos].

:- end_tests(nucleo).

:- begin_tests(validacion).

% errores_de(+Hechos, -Es)
% arma un mazo con los hechos y devuelve sus errores
errores_de(Hechos, Es) :-
    usar_mazo(Hechos),
    errores_mazo(Es).

% una prueba por tipo de error, cada una con un mazo que solo tiene ese error

test(copias_invalidas) :-
    errores_de([mostro(a, 1, luz, 0), mostro(b, 2, luz, 0),
                en_mazo(a, 4), en_mazo(b, 0)], Es),
    Es == [copias_invalidas(a, 4), copias_invalidas(b, 0)].

test(repetida_en_mazo) :-
    errores_de([mostro(a, 1, luz, 0), en_mazo(a, 1), en_mazo(a, 2)], Es),
    Es == [repetida_en_mazo(a)].

test(desconocida) :-
    errores_de([mostro(a, 1, luz, 0), en_mazo(x, 1), en_mano(y)], Es),
    Es == [desconocida(x), desconocida(y)].

test(mano_no_mostro) :-
    errores_de([conjuro(c), en_mano(c)], Es),
    Es == [mano_no_mostro(c)].

% duplicada cuenta mostros y conjuros: b es mostro y conjuro a la vez
test(duplicada) :-
    errores_de([mostro(a, 1, luz, 0), mostro(a, 2, agua, 50),
                mostro(b, 1, luz, 0), conjuro(b)], Es),
    Es == [duplicada(a), duplicada(b)].

test(nivel_invalido) :-
    errores_de([mostro(a, 0, luz, 0), mostro(b, 13, luz, 0)], Es),
    Es == [nivel_invalido(a, 0), nivel_invalido(b, 13)].

test(poder_invalido) :-
    errores_de([mostro(a, 1, luz, -50), mostro(b, 1, luz, 75)], Es),
    Es == [poder_invalido(a, -50), poder_invalido(b, 75)].

test(atributo_invalido) :-
    errores_de([mostro(a, 1, tiempo, 0)], Es),
    Es == [atributo_invalido(a, tiempo)].

% valores que no son enteros se reportan sin lanzar excepcion
test(valores_que_no_son_enteros) :-
    errores_de([mostro(a, siete, luz, 100.0), en_mazo(a, 2.5)], Es),
    Es == [copias_invalidas(a, 2.5), nivel_invalido(a, siete),
           poder_invalido(a, 100.0)].

% un atributo sin valor tambien es invalido (sin el chequeo de tipo, el \+
% ligaria la variable y no lo reportaria)
test(atributo_sin_valor) :-
    errores_de([mostro(c, 1, _, 0)], Es),
    Es = [atributo_invalido(c, V)],
    var(V).

test(mazo_valido) :-
    cargar_mazo('mazos/mitakihara.pl'),
    mazo_valido,
    usar_mazo([]),
    mazo_valido,
    cargar_mazo('mazos/invalido_validacion.pl'),
    \+ mazo_valido.

% el mazo invalido del material da sus nueve errores, ordenados y sin
% repetidos (madoka esta dos veces pero duplicada(madoka) sale una vez)
test(los_nueve_errores_del_material) :-
    cargar_mazo('mazos/invalido_validacion.pl'),
    errores_mazo(Es),
    Es == [desconocida(sayaka), duplicada(madoka), mano_no_mostro(contrato),
           repetida_en_mazo(mami), atributo_invalido(homura, tiempo),
           copias_invalidas(homura, 0), copias_invalidas(kyubey, 4),
           nivel_invalido(walpurgis, 13), poder_invalido(kyubey, 75)].

:- end_tests(validacion).

:- begin_tests(guardar_mazo).

% ida_y_vuelta(-Antes, -Despues)
% guarda la base en un archivo temporal, la vuelve a cargar y devuelve la base
% de antes y la de despues para compararlas
ida_y_vuelta(Antes, Despues) :-
    base_actual(Antes),
    tmp_file(mazo, Archivo),
    guardar_mazo(Archivo),
    cargar_mazo(Archivo),
    base_actual(Despues).

% los cuatro predicados quedan iguales y en el mismo orden
test(ida_y_vuelta_mitakihara) :-
    cargar_mazo('mazos/mitakihara.pl'),
    ida_y_vuelta(Antes, Despues),
    Antes == Despues.

% el mazo invalido se guarda tal cual, con repetidos e invalidos, y despues
% da los mismos errores
test(ida_y_vuelta_invalido) :-
    cargar_mazo('mazos/invalido_validacion.pl'),
    errores_mazo(ErroresAntes),
    ida_y_vuelta(Antes, Despues),
    Antes == Despues,
    errores_mazo(ErroresDespues),
    ErroresAntes == ErroresDespues.

% nombres que necesitan comillas, con tilde o que son operadores
test(nombres_raros) :-
    usar_mazo([mostro('Carta Rara', 1, luz, 0),
               mostro('semilla_de_aflicción', 2, agua, 50),
               mostro(y, 3, fuego, 100), mostro(no, 4, viento, 150),
               mostro('it''s', 5, tierra, 200),
               conjuro('Mundo Chiquito'),
               en_mazo(y, 1), en_mazo(no, 2), en_mano('Carta Rara')]),
    ida_y_vuelta(Antes, Despues),
    Antes == Despues.

% con la base vacia el archivo queda sin hechos y al cargarlo la base sigue vacia
test(base_vacia) :-
    usar_mazo([]),
    ida_y_vuelta(_, Despues),
    Despues == [].

:- end_tests(guardar_mazo).

:- begin_tests(cadena_minima).

% un catalogo donde a, b, c, d y e forman un ciclo: a-b-c-d-e-a (cada par
% comparte una sola caracteristica) y f no es compatible con nadie.
% no tiene en_mazo ni en_mano, la busqueda usa solo el catalogo
ciclo_de_cinco([
    mostro(a, 1, luz, 100),
    mostro(b, 1, agua, 200),
    mostro(c, 2, agua, 300),
    mostro(d, 2, fuego, 400),
    mostro(e, 3, fuego, 100),
    mostro(f, 9, divino, 950)
]).

% pares_compatibles(+Cadena): cada par seguido es compatible
pares_compatibles([_]).
pares_compatibles([A, B | Resto]) :-
    compatibles(A, B),
    pares_compatibles([B | Resto]).

test(de_un_mostro_a_si_mismo) :-
    ciclo_de_cinco(Mazo),
    usar_mazo(Mazo),
    cadena_minima(a, a, C),
    C == [a].

% en el ciclo hay dos caminos de a a d y tiene que salir el corto
test(camino_mas_corto_en_un_ciclo) :-
    ciclo_de_cinco(Mazo),
    usar_mazo(Mazo),
    cadena_minima(a, d, C1),
    C1 == [a, e, d],
    cadena_minima(a, c, C2),
    C2 == [a, b, c].

% sin camino falla, y termina aunque el grafo tenga ciclos
test(sin_camino, fail) :-
    ciclo_de_cinco(Mazo),
    usar_mazo(Mazo),
    cadena_minima(a, f, _).

% una carta que no es mostro no tiene cadena, ni siquiera consigo misma
test(conjuro_no_tiene_cadena, fail) :-
    usar_mazo([mostro(a, 1, luz, 0), conjuro(c)]),
    cadena_minima(c, c, _).

% con un nombre duplicado en el catalogo da una sola respuesta
test(nombre_duplicado) :-
    cargar_mazo('mazos/invalido_validacion.pl'),
    cadena_minima(madoka, madoka, C),
    C == [madoka].

% en mitakihara, para todos los pares: empieza en X, termina en Y y cada par
% seguido es compatible
test(cadenas_validas_en_mitakihara) :-
    cargar_mazo('mazos/mitakihara.pl'),
    forall(( mostro(X, _, _, _), mostro(Y, _, _, _) ),
           ( cadena_minima(X, Y, C),
             C = [X | _],
             last(C, Y),
             pares_compatibles(C) )).

:- end_tests(cadena_minima).

:- begin_tests(cartas, [setup(cargar_mazo('mazos/mitakihara.pl'))]).

% los comparadores que no usan las pruebas publicas
test(mayor_o_igual) :-
    cartas(nivel >= 8, L),
    L == [madoka, oktavia, walpurgis].

test(menor_o_igual) :-
    cartas(poder =< 1500, L),
    L == [kyubey, nagisa, patricia].

test(distinto) :-
    cartas(atributo \= oscuridad y nivel =< 4, L),
    L == [kyubey, patricia].

% comparaciones sin sentido o con una caracteristica que no existe dan []
% sin excepcion, y su negacion la cumplen todos los mostros (los conjuros no)
test(comparaciones_sin_sentido) :-
    cartas(atributo > luz, L1),
    L1 == [],
    cartas(nivel = fuego, L2),
    L2 == [],
    cartas(color = rojo, L3),
    L3 == [],
    cartas(no atributo > luz, L4),
    length(L4, 15).

% no aplicado a una condicion compuesta
test(no_de_una_compuesta) :-
    cartas(no (atributo = oscuridad o nivel < 5), L),
    L == [elly, gertrud, izabel, kyoko, madoka, mami, oktavia, sayaka].

% madoka cumple las dos ramas del o y sale una sola vez
test(o_sin_repetidos) :-
    cartas(atributo = luz o nivel = 8, L),
    L == [kyubey, madoka, mami, oktavia].

% y liga mas fuerte que o, y no mas fuerte que y. si se agrupara al reves,
% walpurgis (oscuridad) no saldria en la primera y en la segunda saldrian 14
test(precedencia_en_cartas) :-
    cartas(nivel = 12 o nivel = 1 y atributo = luz, L1),
    L1 == [kyubey, walpurgis],
    cartas(no nivel = 1 y atributo = luz, L2),
    L2 == [madoka, mami].

% una condicion sin ligar no cuelga, da []
test(condicion_sin_ligar) :-
    cartas(_, L1),
    L1 == [],
    cartas(nivel = 1 y _, L2),
    L2 == [].

:- end_tests(cartas).

:- begin_tests(leer_consulta).

% los cinco ejemplos de la tabla del enunciado
test(las_cinco_consultas) :-
    leer_consulta("ternas con kyubey", Q1),
    Q1 == ternas(kyubey),
    leer_consulta("puentes de madoka a homura", Q2),
    Q2 == puentes(madoka, homura),
    leer_consulta("cadena de kyubey a walpurgis", Q3),
    Q3 == cadena(kyubey, walpurgis),
    leer_consulta("cartas con nivel mayor que 5 y no atributo oscuridad", Q4),
    Q4 == cartas(nivel > 5 y no atributo = oscuridad),
    leer_consulta("cuántas cartas con atributo luz o atributo agua", Q5),
    Q5 == cuantas(atributo = luz o atributo = agua).

% y liga mas fuerte que o, tambien cuando el y va primero
test(precedencia_y_sobre_o) :-
    leer_consulta("cartas con nivel 1 y nivel 2 o atributo luz", Q),
    Q == cartas((nivel = 1 y nivel = 2) o atributo = luz).

% no liga mas fuerte que y: solo niega la primera condicion
test(precedencia_no_sobre_y) :-
    leer_consulta("cartas con no nivel 1 y atributo luz", Q),
    Q == cartas((no nivel = 1) y atributo = luz).

% los tres juntos
test(precedencia_de_los_tres) :-
    leer_consulta("cartas con no nivel 1 o nivel 2 y atributo luz", Q),
    Q == cartas((no nivel = 1) o (nivel = 2 y atributo = luz)).

% o e y son xfy, asi que una cadena de ellos agrupa a la derecha
test(agrupan_a_la_derecha) :-
    leer_consulta("cartas con nivel 1 o nivel 2 o nivel 3", Q1),
    Q1 == cartas(nivel = 1 o (nivel = 2 o nivel = 3)),
    leer_consulta("cartas con nivel 1 y nivel 2 y nivel 3", Q2),
    Q2 == cartas(nivel = 1 y (nivel = 2 y nivel = 3)).

% no es fy, se puede repetir
test(no_doble) :-
    leer_consulta("cartas con no no nivel 1", Q),
    Q == cartas(no (no nivel = 1)).

test(mayor_y_menor_que) :-
    leer_consulta("cartas con poder menor que 1500 y nivel mayor que 2", Q),
    Q == cartas(poder < 1500 y nivel > 2).

% las mayusculas, la tilde de cuantas y los espacios de mas no importan
test(mayusculas_tilde_y_espacios) :-
    leer_consulta("  CUÁNTAS   Cartas con Atributo LUZ ", Q1),
    Q1 == cuantas(atributo = luz),
    leer_consulta("cuantas cartas con\tatributo luz\n", Q2),
    Q2 == cuantas(atributo = luz).

% el termino que sale de la DCG es el mismo que recibe cartas/2
test(el_termino_sirve_para_cartas) :-
    cargar_mazo('mazos/mitakihara.pl'),
    leer_consulta("cartas con nivel mayor que 5 y no atributo oscuridad", cartas(C)),
    cartas(C, L),
    L == [kyoko, madoka, mami, oktavia, sayaka].

% textos vacios, incompletos, con palabras de mas o que no son consultas
test(basura_e_incompletos) :-
    forall(member(T, ["", "   ", "ternas con", "ternas con kyubey madoka",
                      "puentes de madoka", "cartas con nivel 5 y",
                      "cartas con nivel 1 o", "cartas con no",
                      "cartas con nivel mayor 5", "cartas con color rojo",
                      "cuantas cartas atributo luz", "dame todas las cartas"]),
           \+ leer_consulta(T, _)).

% las palabras de la gramatica no sirven de nombre ni de valor
test(palabras_reservadas) :-
    \+ leer_consulta("cartas con atributo y", _),
    \+ leer_consulta("ternas con no", _),
    \+ leer_consulta("ternas con 5", _).

:- end_tests(leer_consulta).

:- begin_tests(mazo_propio, [setup(cargar_mazo('mazos/fauna_venezolana.pl'))]).

test(es_valido) :-
    errores_mazo(E),
    E == [],
    mazo_valido.

% el enunciado pide al menos 6 ternas. tambien reviso la de copia: chiguire esta
% en la mano y en el mazo, guacharo solo en la mano
test(seis_ternas_o_mas) :-
    salida_de_mundo_chiquito(Lineas),
    length(Lineas, K),
    K >= 6,
    memberchk("chiguire araguato chiguire", Lineas),
    \+ terna(guacharo, _, guacharo).

% guacamaya y araguato solo comparten el poder. las otras dos parejas comparten
% dos cosas
test(compatibles_del_mazo) :-
    compatibles(guacamaya, araguato),
    \+ compatibles(turpial, morrocoy),
    \+ compatibles(chiguire, cachicamo).

test(puentes_del_mazo) :-
    puentes(chiguire, cachicamo, P),
    P == [araguato, danta, morrocoy].

% la cadena mas larga del mazo
test(cadena_del_mazo) :-
    cadena_minima(anaconda, turpial, C),
    C == [anaconda, caiman, danta, araguato, zamuro, turpial].

test(consulta_del_mazo) :-
    leer_consulta("cartas con atributo tierra y no nivel 3", cartas(C)),
    cartas(C, L),
    L == [araguato, danta, morrocoy].

:- end_tests(mazo_propio).
