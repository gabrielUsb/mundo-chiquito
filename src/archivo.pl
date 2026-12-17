:- encoding(utf8).

% archivo de mazo: cargar_mazo/1 y guardar_mazo/1

%! cargar_mazo(+Archivo)
%
% borra el catalogo, el mazo y la mano actuales y carga los hechos de Archivo.
% no valida nada: un mazo con nivel 13 o con 4 copias se carga igual, eso lo
% reporta errores_mazo/1.
cargar_mazo(Archivo) :-
    setup_call_cleanup(
        open(Archivo, read, Entrada, [encoding(utf8)]),
        ( borrar_mazo, leer_hechos(Entrada) ),
        close(Entrada)).

% borrar_mazo: deja vacios el catalogo, el mazo y la mano
borrar_mazo :-
    retractall(mostro(_, _, _, _)),
    retractall(conjuro(_)),
    retractall(en_mazo(_, _)),
    retractall(en_mano(_)).

% leer_hechos(+Entrada)
% lee termino por termino hasta end_of_file y va metiendo con assertz los hechos
% del mazo en el mismo orden del archivo (guardar_mazo/1 necesita ese orden)
leer_hechos(Entrada) :-
    read(Entrada, Termino),
    (   Termino == end_of_file
    ->  true
    ;   agregar_si_es_del_mazo(Termino),
        leer_hechos(Entrada)
    ).

% si es uno de los cuatro hechos del mazo lo agrega, si no (directivas, reglas,
% otros predicados) lo ignora
agregar_si_es_del_mazo(Termino) :-
    (   es_hecho_del_mazo(Termino)
    ->  assertz(Termino)
    ;   true
    ).

% el nonvar va primero porque un "_." suelto en el archivo llega como variable
% y functor/3 con una variable da error de instanciacion
es_hecho_del_mazo(Termino) :-
    nonvar(Termino),
    functor(Termino, Nombre, Aridad),
    hecho_del_mazo(Nombre, Aridad).

% los cuatro hechos que puede traer un archivo de mazo
hecho_del_mazo(mostro, 4).
hecho_del_mazo(conjuro, 1).
hecho_del_mazo(en_mazo, 2).
hecho_del_mazo(en_mano, 1).

%! guardar_mazo(+Archivo)
%
% escribe el catalogo, el mazo y la mano en Archivo, un hecho por linea y con
% punto al final, de modo que cargar_mazo/1 deje la base igual. no valida ni
% quita repetidos, lo que haya en la base se guarda tal cual
guardar_mazo(Archivo) :-
    setup_call_cleanup(
        open(Archivo, write, Salida, [encoding(utf8)]),
        escribir_mazo(Salida),
        close(Salida)).

% escribir_mazo(+Salida)
% cada grupo sale en el orden de sus clausulas, que es lo que tiene que quedar
% igual al volver a cargar. los comentarios read/2 los ignora
escribir_mazo(Salida) :-
    format(Salida, "% mazo guardado con guardar_mazo/1~n", []),
    escribir_grupo(Salida, mostros, mostro(_, _, _, _)),
    escribir_grupo(Salida, conjuros, conjuro(_)),
    escribir_grupo(Salida, mazo, en_mazo(_, _)),
    escribir_grupo(Salida, mano, en_mano(_)).

% escribir_grupo(+Salida, +Titulo, +Hecho)
% escribe todos los hechos que unifican con Hecho, con un comentario antes
escribir_grupo(Salida, Titulo, Hecho) :-
    findall(Hecho, call(Hecho), Hechos),
    format(Salida, "~n% ~w~n", [Titulo]),
    escribir_hechos(Hechos, Salida).

% escribir_hechos(+Hechos, +Salida)
% ~q pone comillas donde hacen falta ('Carta Rara') para que read/2 lo lea igual.
% la lista va de primera para que prolog separe [] de [_|_] por el primer
% argumento y no quede punto de eleccion. en SWI 9 ese punto de eleccion hacia
% que setup_call_cleanup no cerrara el archivo y se guardaba vacio
escribir_hechos([], _).
escribir_hechos([Hecho | Resto], Salida) :-
    format(Salida, "~q.~n", [Hecho]),
    escribir_hechos(Resto, Salida).
