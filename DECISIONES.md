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
- `duplicada` cuenta todas las definiciones del nombre, sea mostro o conjuro. el enunciado no lo dice, pero un nombre que es mostro y conjuro a la vez tambien lo tome como duplicada porque el nombre es lo que identifica la carta
- la 1  es un recorrido por cada tipo de hecho, y los errores que cuentan (repetidas, duplicadas) igual tienen que buscar en toda la base
- la negacion `\+` solo es segura si lo que revisa ya esta ligado. por eso cada clausula primero busca el hecho, que liga el nombre y el valor, y despues niega
- igual hay dos trampas que probe en SWI: `siete >= 1` y `between(1, 12, siete)` lanzan excepcion, y si el hecho trae `_` como atributo, `\+ member(V, [agua, ...])` falla porque member liga la variable, o sea no se reporta. por eso `nivel_valido/1` y los demas preguntan `integer/1` o `atom/1` antes de comparar

**Consecuencias:**
- **Lo que gano:** agregar un tipo de error es agregar una clausula, y un valor de cualquier tipo sale como error en vez de reventar
- **Lo que pierdo:** los nombres los supongo atomos. si un nombre viene como variable (`en_mazo(_, 1)`) no sale como `desconocida`, porque `\+ en_catalogo(_)` falla apenas hay una carta en el catalogo. es el caso tipico de negacion insegura y no lo cubro porque un mazo normal no lo trae

## D3. La DCG de las consultas y la precedencia de no, y, o

**Contexto:** `leer_consulta/2` tiene que reconocer el texto con una DCG propia y devolver el mismo termino que recibe `cartas/2`, con `no` ligando mas fuerte que `y` y `y` mas que `o`, sin parentesis. las mayusculas, la tilde de cuantas y los espacios de mas no importan

**Opciones:**
1. una regla con recursion por la izquierda, `condicion --> condicion, [o], conjuncion`, que es como se escribe la gramatica en papel
2. leer la condicion plana (simple, conector, simple...) y despues reagruparla por precedencia con prolog normal
3. una regla por nivel de precedencia (`condicion` para o, `conjuncion` para y, `negacion` para no, y `simple`) con recursion por la derecha

**Decisión:** la 3, en `src/dcg.pl`
- la precedencia sale sola: `condicion` solo ve conjunciones enteras, asi un `y` siempre queda adentro de un `o`, y `no` agarra solo la condicion de al lado. `no nivel 1 y atributo luz` da `(no nivel = 1) y atributo = luz`
- la recursion por la derecha da `a o (b o c)`, que es justo el `xfy` de los operadores, y `negacion` se llama a si misma como el `fy` (`no no nivel 1`). termina siempre porque antes de cada llamada recursiva se lee al menos una palabra
- la 1 la probe en SWI: con la regla recursiva primero se llama a si misma sin leer nada y se cuelga hasta con un texto bueno. con el caso base primero da la primera respuesta pero agrupada al reves, `(a o b) o c`, y con un texto malo (`nivel 1 o`) se cuelga igual
- la 2 son dos pasadas, y reagrupar es justo lo que la DCG ya hace sola
- antes de la DCG paso el texto a minusculas, lo separo con `split_string/4` y cada palabra queda como numero o atomo. la tilde de cuantas la acepta la gramatica con dos clausulas
- `no`, `y`, `o`, `mayor`, `menor` y `que` no sirven de nombre ni de valor, asi `cartas con atributo y` falla en vez de dar `atributo = y`. no reviso contra el catalogo: `nivel mayor que luz` se lee bien y `cartas/2` da `[]`
- `once/1` en `leer_consulta/2` porque las reglas de dos clausulas dejan puntos de eleccion abiertos. revise que cada texto de las pruebas da un solo arbol, o sea no se pierde ninguna respuesta

**Consecuencias:**
- **Lo que gano:** la gramatica se lee igual que la tabla de precedencia, cada nivel son dos lineas y no hay texto que la cuelgue
- **Lo que pierdo:** si no hay `o`, la segunda clausula de `condicion` vuelve a leer la conjuncion desde el inicio (igual con `y`). factorizando con un `resto_o` se evita, pero queda menos parecida a la gramatica y con consultas de una linea no se nota. y un nombre con mayusculas o espacios (`'Carta Rara'`) no se puede escribir en una consulta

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

## D5. Como evaluo una condicion

**Contexto:** `cartas/2` recibe una condicion armada con `no`, `y`, `o` y comparaciones como `nivel > 5`, y tiene que dar los mostros que la cumplen. el enunciado no dice que hacer con comparaciones sin sentido como `atributo > luz` o `nivel = fuego`

**Opciones:**
1. traducir la condicion a una meta de prolog (`y` a `,`, `o` a `;`, `no` a `\+`, `nivel > 5` a `Nivel > 5`) y llamarla con `call/1`
2. un interprete por casos: una clausula para `y`, `o` y `no`, y otra para las comparaciones que separa la condicion con `=..` y compara con `call/3`

**Decisión:** la 2, en `src/condiciones.pl` (`cumple/2`)
- la 1 es mas corta pero `atributo > luz` termina en `luz > luz`, que lanza un `type_error` (lo probe)
- en la 2 cada comparacion decide que hacer: `=` y `\=` usan `==` y `\==` para no ligar nada, y `<`, `>`, `=<`, `>=` solo comparan si los dos lados son numeros, si no la condicion falla. tambien pense en comparar con el orden estandar (`@>`), pero `atributo > luz` daria 8 cartas (oscuridad, tierra y viento van despues de luz alfabeticamente) y eso no significa nada
- o sea `no atributo > luz` la cumplen todos los mostros. una caracteristica que no existe (`color = rojo`) tambien falla
- `no` es `\+` y es segura porque la carta ya esta ligada y comparar nunca liga nada
- `o` va con if-then-else, asi una carta que cumple las dos ramas no sale dos veces
- `nonvar/1` antes de mirar la forma: sin eso `cartas(_, L)` se cuelga, porque la clausula de `y` unifica la variable con `A y B` y se llama a si misma (lo probe, se pasa del millon de inferencias)
- se evalua sobre el hecho `mostro/4` entero y no sobre el nombre, para no mezclar las dos versiones de un nombre duplicado

**Consecuencias:**
- **Lo que gano:** ninguna condicion lanza excepcion ni se cuelga, y agregar un comparador es agregar un hecho `comparador/1`
- **Lo que pierdo:** un error de tipeo en la condicion (`nivle > 5`) da `[]` callado en vez de avisar. y como fallar es "no la cumple", su `no` la cumplen todos, lo que puede sorprender

## D6. La frontera de la busqueda en anchura y por que termina

**Contexto:** `cadena_minima/3` tiene que dar la cadena mas corta entre dos mostros del catalogo, con busqueda en anchura y terminando siempre. el grafo de `compatibles/2` tiene ciclos (en mitakihara todos los mostros estan conectados entre si) y tambien puede pasar que no haya camino

**Opciones:**
1. profundidad iterativa: probar cadenas de largo 1, 2, 3... con `length/2` y una busqueda en profundidad
2. anchura con una cola de caminos, marcando cada mostro como visitado cuando se saca de la cola
3. anchura con una cola de caminos, marcando cada mostro como visitado cuando entra a la cola

**Decisión:** la 3, en `src/busqueda.pl`. la frontera es una lista de caminos guardados al reves (`[Actual, ..., X]`): saco el primero, los caminos nuevos van al final con `append/3` y al llegar a `Y` hago `reverse/2`
- la 1 no: sin un limite no termina cuando no hay camino, y con limite repite el trabajo de los largos anteriores en cada vuelta
- la 2 funciona pero encola de mas, un mostro puede entrar varias veces antes de que lo saquen. de kyubey a walpurgis encola 32 caminos y la 3 solo 13
- termina porque cada mostro entra a la cola como mucho una vez y el catalogo es finito, asi que hay a lo sumo una expansion por mostro. si la cola se vacia `anchura/4` no tiene clausula para `[]` y falla
- los vecinos salen con findall + `sort/2`: sin repetidos y en orden alfabetico, entonces si hay varias cadenas minimas siempre sale la misma
- si `X` no es un mostro falla, hasta con `cadena_minima(X, X, _)`, porque la cadena es de mostros del catalogo
- la compare con una fuerza bruta en los 225 pares de mitakihara y da el mismo largo en todos

**Consecuencias:**
- **Lo que gano:** termina siempre, sin cortes ni puntos de eleccion, y el resultado es reproducible
- **Lo que pierdo:** `append/3` para encolar y `member/2` en los visitados recorren las listas enteras, o sea es cuadratico en la cantidad de mostros. con catalogos de unas decenas de cartas no se nota

## D7. Sin cortes, y el punto de eleccion de guardar_mazo

**Contexto:** el enunciado pide que cada corte diga si es verde o rojo. preferi no usar ninguno y que los predicados del enunciado no dejen puntos de eleccion, porque plunit avisa con "Test succeeded with choicepoint". al probar en SWI 9.2.9 y 9.0.4 (con la imagen de docker) salio que `guardar_mazo/1` si dejaba uno: `escribir_hechos/2` tenia la lista de segundo argumento y SWI 9 no separa `[]` de `[_|_]` ahi (el 11 si). como `setup_call_cleanup/3` no cierra el archivo mientras quede un punto de eleccion, se guardaba vacio y fallaba la ida y vuelta (la publica y tres mias)

**Opciones:**
1. un corte verde en la clausula de `[]` de `escribir_hechos/2`
2. `once/1` alrededor de `escribir_mazo/1` dentro de `setup_call_cleanup/3`
3. cambiar el orden de los argumentos de `escribir_hechos/2` para que la lista vaya de primera

**Decisión:** la 3, en `src/archivo.pl`. con la lista de primera la indexacion por el primer argumento separa las dos clausulas en cualquier version, sin corte
- la 1 y la 2 tambien lo arreglarian, pero tapan el punto de eleccion en vez de evitar que aparezca
- en lo demas no hace falta cortar: lo que puede repetir se junta con findall y `sort/2` (D1, D2, `cartas/2`), lo que tiene que quedarse con una sola rama usa if-then-else (el `o` de `cumple/2`, `convertir_partes/2`), la negacion es `\+` y `leer_consulta/2` usa `once/1` porque la gramatica no es ambigua (D3)
- revise con `call_cleanup/2` que cada predicado del enunciado termine sin punto de eleccion en 11.0.1, 9.2.9 y 9.0.4

**Consecuencias:**
- **Lo que gano:** no hay ningun `!` que comentar ni rojo que justificar, y las dos suites pasan sin advertencias en las tres versiones
- **Lo que pierdo:** que algo sea determinista depende de detalles como el orden de los argumentos, que no se ven a simple vista, por eso quedo comentado en `escribir_hechos/2`. y if-then-else y `once/1` igual cortan por dentro, solo que no queda un `!` suelto
