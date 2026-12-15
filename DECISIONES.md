# Decisiones de diseño

------------

## D1. Ternas sin repetidos y regla de copias

**Contexto:** `mundo_chiquito/0` tiene que imprimir cada terna una vez y en orden, y `B` puede ser `M` solo si esa carta tambien esta en el mazo. si no hago nada salen repetidas, porque `cargar_mazo/1` carga los mazos tal cual. lo medi con mitakihara (8 ternas): salen 13 si `en_mano(madoka)` esta dos veces, 15 si `mami` tiene dos `en_mazo` y 27 si `mami` esta dos veces en el catalogo. o sea vienen de la mano, del mazo y del catalogo, y ademas el backtracking no las da en orden

**Opciones:**
1. que `terna/3` no repita (findall, sort y despues `member`)
2. dejar que `terna/3` repita y quitarlas al final con `setof/3`
3. igual que la 2 pero con `findall/3` y `sort/2` sobre las lineas `"M P B"`

**Decisión:** la 3, en `src/nucleo.pl`. `sort/2` ordena y quita las repetidas de una vez, vengan de donde vengan. ordeno los strings que se imprimen y no los terminos `M-P-B` porque lo que se pide es el orden de las lineas
- la 2 no: `setof` falla si no hay ternas y `mundo_chiquito` en ese caso tiene que tener exito sin imprimir nada
- la 1 no: `terna/3` armaria la lista entera en cada llamada, hasta para preguntar `terna(kyubey, mami, kyubey)`
- las copias salen de pedir que `B` este en el mazo (`en_el_mazo/1`), sin caso aparte: `terna(kyubey, mami, kyubey)` si porque kyubey esta en el mazo, `terna(madoka, _, madoka)` no
- `en_mazo(N, 0)` no cuenta como estar en el mazo. un conjuro nunca entra porque `compatibles/2` pide `mostro/4` de los dos lados
- `puentes/3` es lo mismo: findall de los `P` de `terna(M, P, B)` y `sort/2`, o sea `M` en la mano y `B` en el mazo como en la jugada

**Consecuencias:**
- **Lo que gano:** las repetidas se quitan en un solo lugar y `terna/3` sigue siendo una relacion normal que sirve con cualquier argumento libre
- **Lo que pierdo:** `terna/3` sola puede repetir, quien la use con findall tiene que ordenar. y se calculan todas las repetidas antes de quitarlas, aunque con mazos de 60 cartas no se nota

## D2. Cómo `errores_mazo` reúne todos los errores

**Contexto:** `errores_mazo/1` tiene que dar todos los errores del catalogo, el mazo y la mano ordenados con `sort/2`, y `mazo_valido/0` tiene exito si no hay ninguno. como `cargar_mazo/1` no valida nada (D4), los valores pueden ser de cualquier tipo: un nivel `siete`, copias `2.5` o un atributo `_` si el archivo lo trae asi

**Opciones:**
1. recorrer el catalogo, el mazo y la mano con recursion e ir acumulando los errores en una lista
2. un predicado `error_mazo/1` con una clausula por tipo de error y juntarlos con `setof/3`
3. el mismo `error_mazo/1` pero con `findall/3` y despues `sort/2`

**Decisión:** la 3, en `src/validacion.pl`. cada clausula busca un hecho y revisa con `\+` si esta mal, y findall junta todo lo que sale por backtracking
- la 2 no `setof` falla si no hay errores y un mazo valido tiene que dar `[]`. findall da `[]` y `sort/2` igual ordena y quita repetidos (`duplicada(madoka)` sale una vez por cada definicion, `repetida_en_mazo(mami)` una por cada hecho)
- la 1  es un recorrido por cada tipo de hecho, y los errores que cuentan (repetidas, duplicadas) igual tienen que buscar en toda la base
- la negacion `\+` solo es segura si lo que revisa ya esta ligado. por eso cada clausula primero busca el hecho, que liga el nombre y el valor, y despues niega
- igual hay dos trampas que probe en SWI: `siete >= 1` y `between(1, 12, siete)` lanzan excepcion, y si el hecho trae `_` como atributo, `\+ member(V, [agua, ...])` falla porque member liga la variable, o sea no se reporta. por eso `nivel_valido/1` y los demas preguntan `integer/1` o `atom/1` antes de comparar

**Consecuencias:**
- **Lo que gano:** agregar un tipo de error es agregar una clausula, y un valor de cualquier tipo sale como error en vez de reventar
- **Lo que pierdo:** los nombres los supongo atomos. si un nombre viene como variable (`en_mazo(_, 1)`) no sale como `desconocida`, porque `\+ en_catalogo(_)` falla apenas hay una carta en el catalogo. es el caso tipico de negacion insegura y no lo cubro porque un mazo normal no lo trae

## D4. Cómo cargo y guardo un archivo de mazo

**Contexto:** `cargar_mazo/1` borra la base y mete lo del archivo. un mazo invalido igual se tiene que cargar (eso lo reporta `errores_mazo/1`) y en el mismo orden, para que `guardar_mazo/1` reproduzca la base exacta. el enunciado no dice que hacer si el archivo trae algo que no sean los cuatro hechos

**Opciones:**
1. `retractall` y `consult/1` del archivo
2. `read/2` y `assertz/1` de todo lo que salga
3. `read/2` y `assertz/1` solo de `mostro/4`, `conjuro/1`, `en_mazo/2` y `en_mano/1`, lo demas se ignora

**Decisión:** la 3, en `src/archivo.pl`. las otras dos las probe en SWI:
- la 1 ejecuta las directivas del archivo, y al cargar un segundo mazo tira un warning `Redefined static procedure` por cada predicado
- la 2 acepta lo que sea: una regla del archivo queda como codigo y un `foo(bar).` crea un predicado nuevo
- abro antes de borrar, asi si el archivo no existe la base queda como estaba. `setup_call_cleanup/3` lo cierra aunque `read/2` falle a mitad
- `nonvar/1` va antes de `functor/3` porque un `_.` suelto llega como variable
- `guardar_mazo/1` escribe los cuatro grupos, cada uno en el orden de sus clausulas, con `~q` para que salgan comillas donde hacen falta (`'Carta Rara'`, `'it''s'`). el orden entre grupos no importa, la base solo depende del orden dentro de cada predicado. lo probe con nombres que son operadores (`y`, `no`) y con valores sin ligar y la ida y vuelta da la misma base

**Consecuencias:**
- **Lo que gano:** el archivo no ejecuta nada ni mete codigo, y la base queda igual al archivo, con duplicados e invalidos, que es lo que necesitan `errores_mazo/1` y `guardar_mazo/1`
- **Lo que pierdo:** lo que no es del mazo se ignora callado (un `mostr(...)` mal escrito desaparece sin aviso), y si hay un error de sintaxis a mitad queda cargado lo leido hasta ahi
- **Lo haría distinto:** juntaria lo ignorado en una lista y lo mostraria como advertencia al final
