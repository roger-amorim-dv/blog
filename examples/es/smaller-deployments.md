---
title: "Por qué conviene hacer despliegues pequeños"
date: "2026-12-15"
topic: "DevOps"
summary: "Una migración de base de datos muestra cómo facilitar la vuelta a la versión anterior."
art: cubes
---

Una solicitud de cambios modifica el nombre de una columna de la base de datos y actualiza todas las consultas que la leen. Las pruebas pasan. A mitad del despliegue, las instancias antiguas de la aplicación siguen buscando la columna por su nombre anterior.

El período que merece más atención es aquel en el que conviven ambas versiones.

## Deja espacio para las dos versiones

Primero añade la columna nueva. Despliega una versión que escriba en ambas y siga leyendo la original. Cuando todos los procesos de escritura estén actualizados, copia los registros antiguos en lotes pequeños y compara las dos columnas.

En el siguiente despliegue ya puedes leer la columna nueva. Sigue escribiendo en ambas mientras exista la posibilidad de volver atrás. Si la nueva lectura da problemas, la versión anterior seguirá teniendo los datos que necesita.

## Deja la limpieza para después

Elimina la columna antigua solo cuando todos los procesos hayan dejado de leerla y escribir en ella, y el equipo haya descartado volver a una versión que la necesite. Revisa también las tareas programadas y las consultas de los informes. Una exportación semanal puede sobrevivir a varios despliegues diarios.
