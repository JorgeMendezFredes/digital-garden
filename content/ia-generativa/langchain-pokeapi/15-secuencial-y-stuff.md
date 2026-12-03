---
title: "Dos pasos para una misión o todas las fichas en un prompt"
description: "Encadenar dos prompts deja que el título alimente la descripción; juntar documentos en uno solo resuelve la comparación en una llamada. Dos formas de repartir el trabajo, con costos distintos."
tags:
  - langchain
  - pokeapi
---

[LangChain con PokéAPI](index.md) · Capítulo 15 de 23

Una misión de la Pokédex necesita título y descripción. Podrías pedirle las dos cosas al modelo en un solo mensaje, y funcionaría. También podrías pedir el título, leerlo, corregirlo si no te gusta, y recién entonces pedir la descripción. La diferencia no es de estilo: es de cuántas llamadas haces, qué puedes revisar en el medio y qué pasa cuando el texto crece.

Este capítulo prueba las dos formas. Ninguna es la correcta; cada una sirve para un tamaño de problema.

Instalación base. La clave para el modelo de chat se configura en el `.env` de la raíz. Sin clave, las respuestas son simuladas y empiezan con `(demo)`. La PokéAPI requiere conexión a internet. [00. Preparar el laboratorio](00-preparar-laboratorio.md) · [Ver notebook en GitHub](https://github.com/JorgeMendezFredes/pokedex-tutorial-langchain/blob/main/aprendizaje/laboratorio/15-secuencial-y-stuff.ipynb)

## Pasar un resultado a otro paso

El segundo prompt tiene un lugar llamado `{titulo}`, y lo llenamos con lo que devolvió el primero. El `StrOutputParser` es el que permite eso: convierte el `AIMessage` en un string que se puede pasar como variable.

Guardar el resultado en `nombre` antes de usarlo no es un detalle: te deja ver qué se produjo. Si el título sale mal, lo notas ahí y no al final de una cadena de cinco pasos.

```python
from langchain_core.prompts import PromptTemplate
from langchain_core.output_parsers import StrOutputParser
from pokedex_langchain.laboratorio import chat, ficha

modelo = chat()
titulo = PromptTemplate.from_template("Inventa un título para una misión sobre {tema}.")
detalle = PromptTemplate.from_template("Escribe una descripción en dos frases para esta misión: {titulo}")
nombre = (titulo | modelo | StrOutputParser()).invoke({"tema": "observar a Eevee"})
print(nombre)
print((detalle | modelo | StrOutputParser()).invoke({"titulo": nombre}))
```

## Stuff: juntar las fichas en la entrada

Para comparar dos Pokémon no hace falta cadena: basta con poner las dos fichas completas en el mismo prompt. Esta estrategia se llama *stuff* y es la más directa que existe. Su límite también es el más obvio: todo tiene que caber en el contexto.

```python
import json

contexto = json.dumps([ficha("pikachu"), ficha("raichu")])
comparar = PromptTemplate.from_template(
    "Compara en español solo los tipos de estas fichas: {fichas}"
)
print((comparar | modelo | StrOutputParser()).invoke({"fichas": contexto}))
```

## Qué deberías ver

En modo demo, la salida es esta:

```text
[modo demo] no hay clave de ningún proveedor: las respuestas y los vectores son simulados y no se llama a ningún servicio. Los datos de PokéAPI sí son reales.
(demo) Encontré a Eevee en el contexto.
(demo) Encontré a Eevee en el contexto.
(demo) Según el contexto, Pikachu es de tipo electric.
```

Y hay que decirlo claro: **el contenido es falso; la plomería es real**. La demo no tiene una regla para inventar títulos, así que cae en la respuesta genérica «encontré a Eevee» y devuelve lo mismo en los dos pasos. Que la segunda línea exista demuestra que el segundo prompt recibió el texto del primero, que es lo único que este capítulo quiere enseñar. Con clave verías un título y una descripción de dos frases construida a partir de él.

La tercera línea muestra el mismo límite por otro lado: enviamos dos fichas, pero la regla de la demo se detiene en el primer nombre que encuentra en el contexto. Con clave, la comparación menciona los tipos de Pikachu y de Raichu.

## Cuándo usar cada una

Secuencial conviene cuando el segundo paso depende de una decisión del primero, cuando quieres revisar el intermedio o cuando cada paso tiene su propio formato. Cuesta una llamada extra y suma latencia.

Stuff conviene cuando los documentos son pocos y la pregunta es comparativa o transversal: el modelo ve todo junto y no pierde relaciones entre fichas. El costo crece con cada documento que agregas, y en algún punto el texto ya no entra. Ese es el tema del capítulo 16.

**Pruébalo tú.** Agrega a Bulbasaur al `json.dumps` y pide una línea por Pokémon. En modo demo la regla sigue contestando por el primer nombre; con clave verás si el modelo respeta el formato que le pediste.

Referencias: [PokéAPI](https://pokeapi.co/docs/v2) · [LangChain](https://docs.langchain.com/oss/python/)

[← 14. Cómo poner a trabajar juntos al buscador y al modelo](14-cadena-rag.md) · [Índice](index.md) · [16. ¿Leer las fichas una por una o repartir la pega? →](16-refine-map-reduce.md)
