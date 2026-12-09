# mundo_chiquito: herramienta para duelistas de Mundo Chiquito en Prolog

Proyecto 2 de CI-3661 (Laboratorio de Lenguajes de Programación I)

## Integrantes

| Nombre | Carnet |
|---|---|
| Gabriel |  |

## Requisitos

- SWI-Prolog 9

## Correr

```
swipl mundo_chiquito.pl
```

## Probar

```
swipl -g run_tests -t halt pruebas.pl
swipl -g run_tests -t halt pruebas_proyecto2.pl
```

## Estructura

| Ruta | Contenido |
|---|---|
| `mundo_chiquito.pl` | Punto de entrada: hechos dinámicos, operadores y carga de `src/` |
| `src/` | Núcleo, búsqueda, validación, archivo de mazo, condiciones y DCG |
| `mazos/` | Mazos de ejemplo |
| `pruebas.pl` | Pruebas propias (plunit) |
| `pruebas_proyecto2.pl` | Pruebas públicas del curso |
