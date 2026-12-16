:- encoding(utf8).

% condiciones: cartas/2

%! cartas(+Cond, -L)
%
% L son los mostros del catalogo que cumplen Cond, ordenados y sin repetidos.
% Cond se arma con los operadores no, y, o (declarados en mundo_chiquito.pl) y
% comparaciones como nivel > 5 o atributo = luz. los conjuros nunca entran
cartas(Cond, L) :-
    findall(N, carta_que_cumple(Cond, N), Nombres),
    sort(Nombres, L).

% carta_que_cumple(+Cond, -N)
% se evalua sobre el hecho mostro completo y no sobre el nombre, asi si un
% nombre esta dos veces en el catalogo no se mezclan los datos de las dos
carta_que_cumple(Cond, N) :-
    mostro(N, Nivel, Atributo, Poder),
    cumple(mostro(N, Nivel, Atributo, Poder), Cond).

% cumple(+Carta, +Cond)
% el nonvar va primero porque con una condicion sin ligar la clausula de "y"
% la unificaria con A y B y se llamaria a si misma para siempre
cumple(Carta, Cond) :-
    nonvar(Cond),
    cumple_condicion(Carta, Cond).

% cumple_condicion(+Carta, +Cond)
% un caso por cada forma que puede tener la condicion
cumple_condicion(Carta, A y B) :-
    cumple(Carta, A),
    cumple(Carta, B).
cumple_condicion(Carta, A o B) :-
    % con if-then-else una carta que cumple las dos sale una sola vez
    (   cumple(Carta, A)
    ->  true
    ;   cumple(Carta, B)
    ).
cumple_condicion(Carta, no A) :-
    % es segura: Carta ya esta ligada y comparar nunca liga nada
    \+ cumple(Carta, A).
cumple_condicion(Carta, Cond) :-
    Cond =.. [Op, Caracteristica, Valor],
    comparador(Op),
    valor_de(Caracteristica, Carta, ValorCarta),
    comparar(Op, ValorCarta, Valor).

% los seis comparadores que acepta una condicion
comparador(=).
comparador(\=).
comparador(<).
comparador(>).
comparador(=<).
comparador(>=).

% valor_de(+Caracteristica, +Carta, -Valor)
% una caracteristica que no es de estas tres (color = rojo) no tiene valor y la
% condicion falla
valor_de(nivel, mostro(_, Nivel, _, _), Nivel).
valor_de(atributo, mostro(_, _, Atributo, _), Atributo).
valor_de(poder, mostro(_, _, _, Poder), Poder).

% comparar(+Op, +ValorCarta, +Valor)
% = y \= comparan con == y \== para no ligar nada. las otras cuatro solo si
% los dos lados son numeros: atributo > luz no da excepcion, solo falla
comparar(=, ValorCarta, Valor) :-
    ValorCarta == Valor.
comparar(\=, ValorCarta, Valor) :-
    ValorCarta \== Valor.
comparar(Op, ValorCarta, Valor) :-
    numerico(Op),
    number(ValorCarta),
    number(Valor),
    call(Op, ValorCarta, Valor).

numerico(<).
numerico(>).
numerico(=<).
numerico(>=).
