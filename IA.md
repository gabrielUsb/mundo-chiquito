# Declaración de uso de IA


## Herramientas y para qué las usé
| Herramienta | Parte del proyecto | Propósito |
|---|---|---|
| Gemini | `archivo.pl` (`cargar_mazo/1`, `guardar_mazo/1`) y D4 | Consultas sobre el uso seguro de `setup_call_cleanup/3` con `read/2`, `format/3` con `~q` para sobrevivir comillas en la ida y vuelta, y la indexacion por primer argumento en SWI-Prolog 9. |
| Gemini | `nucleo.pl` (`compatibles/2`, `terna/3`, `mundo_chiquito/0`, `puentes/3`) y D1 | Verificar por que `sort/2` sobre strings `"M P B"` garantiza el orden lexicografico y elimina duplicados de mano, mazo y catalogo, y revisar el uso de `==` para evitar unificaciones accidentales en `coincide/3`. |
| Gemini | `validacion.pl` (`errores_mazo/1`, `mazo_valido/0`) y D2 | Entender los casos de negacion por falla insegura (`\+`) frente a valores no enteros o variables libres (`_`), y por que usar `findall/3` + `sort/2` en lugar de `setof/3`. |
| Gemini | `busqueda.pl` (`cadena_minima/3`) y D6 | Revisar la representacion de la frontera en la busqueda en anchura (caminos invertidos) y la diferencia entre marcar visitados al encolar frente a marcarlos al desencolar. |
| Gemini | `condiciones.pl` (`cumple/2`, `cartas/2`) y D5 | Consultar como usar `=..` y `call/3` de forma segura en un interprete de condiciones y como proteger `cumple/2` con `nonvar/1` para que no se cuelgue con condiciones libres. |
| Gemini | `dcg.pl` (`leer_consulta/2`) y D3 | Repasar como estructurar una DCG por niveles de precedencia con recursion por la derecha para emular operadores `xfy`/`fy` sin entrar en ciclos infinitos. |

## Sugerencias rechazadas o corregidas

- **Uso de `consult/1` o `setof/3`:** Al inicio considere usar `consult/1` en `cargar_mazo/1` y `setof/3` en `mundo_chiquito/0` y `errores_mazo/1`. Los descarte porque `consult/1` ejecuta directivas y lanza advertencias `Redefined static procedure`, y `setof/3` falla cuando no hay soluciones en lugar de devolver `[]` o terminar sin imprimir.
- **Recursion por la izquierda en la DCG:** Aunque la gramatica en papel suele escribirse como `condicion --> condicion, [o], conjuncion`, en Prolog se cuelga por recursion por la izquierda (o asocia al reves). Lo corregi pasando a recursion por la derecha con un no terminal por nivel de precedencia.
- **Cortes para eliminar puntos de eleccion en `guardar_mazo/1`:** Cuando SWI-Prolog 9.2.9 y 9.0.4 fallaban la prueba de ida y vuelta porque `escribir_hechos/2` dejaba un punto de eleccion (impidiendo que `setup_call_cleanup/3` cerrara el archivo), la solucion directa habria sido poner un `!` verde o envolver la llamada en `once/1`. Preferi invertir los argumentos de `escribir_hechos(Hechos, Salida)` para que la lista quedara de primera y la indexacion separara `[]` de `[_|_]` de forma natural, dejando el proyecto sin ningun `!`.
- **Comparar atributos con orden estandar (`@>`) o traducir condiciones a `call/1`:** Descarte usar `call/1` directo porque `atributo > luz` lanzaba `type_error`, y descarte `@>` porque no tiene sentido que `oscuridad > luz` de verdadero solo por orden alfabetico. En su lugar, hice que las comparaciones numericas exijan `number/1` en ambos lados y si no fallan en silencio.