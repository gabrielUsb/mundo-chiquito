:- encoding(utf8).

% Mundo Chiquito en Prolog (CI-3661, proyecto 2)
%
% punto de entrada del proyecto. aquí van los hechos dinámicos y los operadores
% de las consultas, y después se carga cada parte desde src/
%
% uso:  swipl mundo_chiquito.pl

% la base de conocimiento: catálogo, mazo y mano
% son dinámicos porque cargar_mazo/1 los borra y los vuelve a llenar
:- dynamic mostro/4.     % mostro(Nombre, Nivel, Atributo, Poder)
:- dynamic conjuro/1.    % conjuro(Nombre)
:- dynamic en_mazo/2.    % en_mazo(Nombre, Copias)
:- dynamic en_mano/1.    % en_mano(Nombre)

% operadores de las condiciones, tal cual los pide el enunciado
% no liga más fuerte que y, y y más fuerte que o
% se declaran antes de cargar src/ para que todos los archivos los puedan usar
:- op(900, fy,  no).
:- op(950, xfy, y).
:- op(960, xfy, o).

% cada parte del proyecto en su archivo
:- ensure_loaded('src/archivo').      % cargar_mazo/1, guardar_mazo/1
:- ensure_loaded('src/nucleo').       % compatibles/2, terna/3, mundo_chiquito/0, puentes/3
:- ensure_loaded('src/validacion').   % errores_mazo/1, mazo_valido/0
:- ensure_loaded('src/busqueda').     % cadena_minima/3
:- ensure_loaded('src/condiciones').  % cartas/2
:- ensure_loaded('src/dcg').          % leer_consulta/2
