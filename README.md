# mundo_chiquito: herramienta para duelistas de Mundo Chiquito en Prolog

Proyecto 2 de CI-3661 (Laboratorio de Lenguajes de Programación I)

## Integrantes

| Nombre | Carnet |
|---|---|
| Gabriel | 15-11278 |

## Requisitos

- SWI-Prolog 9. lo probe en 9.2.9 y 9.0.4 (con la imagen `swipl` de docker) y en 11.0.1, las dos suites pasan sin advertencias en las tres

## Correr

```
swipl mundo_chiquito.pl
```

eso carga todo y deja el toplevel listo. primero se carga un mazo y despues se pregunta:

```prolog
?- cargar_mazo('mazos/mitakihara.pl').
true.

?- mundo_chiquito.
kyubey mami elsa_maria
kyubey mami homura
kyubey mami kyubey
madoka kyubey mami
madoka mami elsa_maria
madoka mami homura
madoka mami kyubey
madoka oktavia sayaka
true.

?- compatibles(madoka, mami).
true.

?- terna(kyubey, mami, kyubey).
true.

?- puentes(madoka, homura, Ps).
Ps = [mami].

?- cadena_minima(kyubey, walpurgis, C).
C = [kyubey, mami, elsa_maria, walpurgis].

?- mazo_valido.
true.

?- cartas(nivel > 5 y no atributo = oscuridad, L).
L = [kyoko, madoka, mami, oktavia, sayaka].

?- leer_consulta("cartas con nivel 1 o nivel 2 y atributo luz", Q).
Q = cartas(nivel=1 o nivel=2 y atributo=luz).

?- leer_consulta("cuántas cartas con atributo luz o atributo agua", Q).
Q = cuantas(atributo=luz o atributo=agua).
```

prolog escribe la consulta de precedencia sin parentesis porque `y` liga mas fuerte que `o`, o sea es `nivel=1 o (nivel=2 y atributo=luz)`

con el mazo invalido del material salen sus nueve errores:

```prolog
?- cargar_mazo('mazos/invalido_validacion.pl'), errores_mazo(E).
E = [desconocida(sayaka), duplicada(madoka), mano_no_mostro(contrato),
     repetida_en_mazo(mami), atributo_invalido(homura, tiempo),
     copias_invalidas(homura, 0), copias_invalidas(kyubey, 4),
     nivel_invalido(walpurgis, 13), poder_invalido(kyubey, 75)].
```

y `guardar_mazo('copia.pl')` escribe la base actual en un archivo que `cargar_mazo/1` vuelve a dejar igual

## Probar

```
swipl -g run_tests -t halt pruebas.pl
swipl -g run_tests -t halt pruebas_proyecto2.pl
```

`pruebas.pl` son las mias (66, por unidad: operadores, carga, nucleo, validacion, guardado, busqueda, cartas, consultas y el mazo propio). cubren lo que pide el enunciado: ternas con copias, los errores de validacion, la ida y vuelta de `guardar_mazo` y `cargar_mazo` y la precedencia de las consultas. `pruebas_proyecto2.pl` son las 20 publicas del curso

## Estructura

| Ruta | Contenido |
|---|---|
| `mundo_chiquito.pl` | punto de entrada: hechos dinamicos, operadores `no`, `y`, `o` y carga de `src/` |
| `src/archivo.pl` | `cargar_mazo/1` y `guardar_mazo/1` |
| `src/nucleo.pl` | `compatibles/2`, `terna/3`, `mundo_chiquito/0` y `puentes/3` |
| `src/validacion.pl` | `errores_mazo/1` y `mazo_valido/0` |
| `src/busqueda.pl` | `cadena_minima/3`, busqueda en anchura |
| `src/condiciones.pl` | `cartas/2` |
| `src/dcg.pl` | `leer_consulta/2`, la DCG de las consultas en español |
| `mazos/` | los dos mazos del material y el mazo propio |
| `pruebas.pl` | pruebas propias (plunit) |
| `pruebas_proyecto2.pl` | pruebas publicas del curso |
| `DECISIONES.md` | las decisiones de diseño en formato ADR (D1 a D7) |
| `IA.md` | declaracion de uso de IA |

## Mazo propio

`mazos/fauna_venezolana.pl`: animales de los llanos, la selva y los rios. 15 mostros, 3 conjuros (`mundo_chiquito`, `crecida` y `sequia`) y en la mano `chiguire`, `tonina` y `guacharo`. es valido y da 32 ternas

algunas cosas estan puestas a proposito para probar las reglas:

- `chiguire` esta en la mano y en el mazo, asi salen ternas con copia como `chiguire araguato chiguire`. `guacharo` solo esta en la mano y no las tiene
- `guacamaya` y `araguato` son compatibles solo por el poder (1500)
- `turpial` y `morrocoy` comparten nivel y poder, y `chiguire` y `cachicamo` nivel y atributo: dos en comun, no son compatibles
- todos los mostros quedan conectados por `compatibles/2`, la cadena mas larga es de 6

```prolog
?- cargar_mazo('mazos/fauna_venezolana.pl').
true.

?- puentes(chiguire, cachicamo, Ps).
Ps = [araguato, danta, morrocoy].

?- cadena_minima(anaconda, turpial, C).
C = [anaconda, caiman, danta, araguato, zamuro, turpial].
```
