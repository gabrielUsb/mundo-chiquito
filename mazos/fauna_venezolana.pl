% mazo propio: fauna venezolana
%
% animales de los llanos, la selva y los rios. se carga con
%   cargar_mazo('mazos/fauna_venezolana.pl')
%
% algunas cosas que puse a proposito:
% - chiguire esta en la mano y en el mazo, asi salen ternas con copia como
%   chiguire araguato chiguire. guacharo esta solo en la mano y no las tiene
% - guacamaya y araguato son compatibles por el poder (1500), no por nivel ni
%   atributo
% - turpial y morrocoy comparten nivel y poder, y chiguire y cachicamo nivel y
%   atributo: dos en comun, no son compatibles
% - de chiguire a cachicamo hay tres puentes: araguato, danta y morrocoy

% catalogo
mostro(chiguire,   3, tierra,    1200).
mostro(morrocoy,   2, tierra,    800).
mostro(cachicamo,  3, tierra,    1000).
mostro(danta,      6, tierra,    2200).
mostro(araguato,   4, tierra,    1500).
mostro(tonina,     5, agua,      1800).
mostro(caiman,     6, agua,      2500).
mostro(anaconda,   8, agua,      2600).
mostro(turpial,    2, viento,    800).
mostro(zamuro,     4, viento,    1400).
mostro(guacamaya,  5, fuego,     1500).
mostro(guacharo,   4, oscuridad, 1400).
mostro(cunaguaro,  6, oscuridad, 2100).
mostro(jaguar,     9, oscuridad, 3000).
mostro(cocuyo,     2, luz,       300).

conjuro(mundo_chiquito).
conjuro(crecida).
conjuro(sequia).

% mazo
en_mazo(chiguire, 2).
en_mazo(morrocoy, 3).
en_mazo(cachicamo, 3).
en_mazo(danta, 2).
en_mazo(araguato, 3).
en_mazo(caiman, 2).
en_mazo(anaconda, 1).
en_mazo(turpial, 3).
en_mazo(zamuro, 3).
en_mazo(guacamaya, 2).
en_mazo(cunaguaro, 2).
en_mazo(jaguar, 1).
en_mazo(cocuyo, 3).
en_mazo(mundo_chiquito, 3).
en_mazo(crecida, 2).
en_mazo(sequia, 1).

% mano
en_mano(chiguire).
en_mano(tonina).
en_mano(guacharo).
