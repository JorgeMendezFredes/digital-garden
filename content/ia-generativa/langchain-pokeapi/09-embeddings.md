---
title: "Buscar un Pokémon cuando se te olvidó el nombre"
description: "Recuerdas un ratón amarillo, no el nombre. Los embeddings convierten la pista en un vector comparable con las fichas, y el coseno dice cuál queda más cerca."
tags:
  - langchain
  - pokeapi
---

[LangChain con PokéAPI](index.md) · Capítulo 9 de 23

Tienes la imagen en la cabeza: un ratón amarillo que da calambre. No tienes el nombre. Hasta ahora la Pokédex solo sabía buscar si le entregabas la palabra exacta, y «calambre» no aparece en ninguna ficha.

Ese es el problema que resuelven los embeddings: pasar de buscar letras a buscar **significado**. Un embedding es una lista de números que representa un texto. Textos que hablan de lo mismo quedan con números parecidos, aunque no compartan ni una palabra.

Instalación base. Para usar embeddings de un proveedor, configura su clave en el `.env` de la raíz. Sin clave, el laboratorio usa una bolsa de palabras y lo avisa. La PokéAPI requiere conexión a internet. [00. Preparar el laboratorio](00-preparar-laboratorio.md) · [Ver notebook en GitHub](https://github.com/JorgeMendezFredes/pokedex-tutorial-langchain/blob/main/aprendizaje/laboratorio/09-embeddings.ipynb)

## Vectorizar la pista y las fichas

La regla que no se puede romper: **la consulta y los documentos se vectorizan con el mismo modelo**. Cada modelo define sus propios ejes, así que mezclar dos produce números que no se pueden comparar.

Un detalle del corpus que conviene saber: en `src/pokedex_langchain/laboratorio.py` cada Pokémon trae una **descripción escrita para el laboratorio** («Ratón amarillo que almacena y descarga electricidad»). Solo el bloque `Datos de la ficha:` viene de PokéAPI. Están separadas a propósito: así la búsqueda por pistas funciona sin depender de los textos de la API, que son más largos y hablan de videojuegos.

El coseno mide el ángulo entre dos vectores: 1 es la misma dirección, 0 es nada en común. Es una medida de parecido, no una probabilidad de acertar.

```python
import math
from pokedex_langchain.laboratorio import documentos, embeddings

def coseno(a, b):
    return sum(x * y for x, y in zip(a, b, strict=True)) / (math.hypot(*a) * math.hypot(*b))

docs = documentos()
modelo = embeddings()
consulta = modelo.embed_query("el ratón eléctrico amarillo")
vectores = modelo.embed_documents([doc.page_content for doc in docs])
puntajes = [(coseno(consulta, vector), doc.metadata["nombre"])
            for vector, doc in zip(vectores, docs, strict=True)]
print(sorted(puntajes, reverse=True))
```

## Qué deberías ver

Sin clave, la primera línea avisa que los vectores son simulados. Después aparece el ranking:

```text
[modo demo] no hay clave de ningún proveedor: las respuestas y los vectores son simulados y no se llama a ningún servicio. Los datos de PokéAPI sí son reales.
[(0.3127716210856122, 'pikachu'), (0.20851441405707477, 'raichu'), (0.20851441405707477, 'charmander'), (0.20851441405707477, 'bulbasaur'), (0.11180339887498948, 'eevee'), (0.0, 'squirtle')]
```

Pikachu queda primero, y no es magia: en modo demo el vector es una **bolsa de palabras de 96 dimensiones** que cuenta coincidencias literales. Su ficha dice «Ratón amarillo…», así que comparte dos palabras con la pista. Squirtle queda en 0.0 porque no comparte ninguna.

Mira lo que **no** pasó: «eléctrico» y «electricidad» no se reconocieron como la misma palabra. La demo no entiende morfología ni sinónimos; solo suma palabras iguales. Los valores intermedios engañan: Raichu comparte «eléctrico», Bulbasaur comparte solo «el», y Charmander no comparte ninguna palabra con la pista, pero queda empatado con los dos por una colisión del hash en 96 dimensiones.

Con clave, los vectores vienen de `text-embedding-3-small` (1536 dimensiones) y el parecido lo decide un modelo entrenado: «eléctrico» y «electricidad» dejan de ser palabras distintas, y «ratón» se acerca a «roedor». Los números no son comparables con los de la demo, pero el orden sí se puede leer de la misma forma.

## Qué harías sin esto

Volverías a `"ratón" in ficha`, que exige adivinar la palabra exacta que escribió quien armó el catálogo. Funciona mientras el usuario sepa el nombre. En el momento en que describe, se rompe.

**Pruébalo tú.** Cambia la pista por `"roedor eléctrico"`: Raichu salta al primer lugar y Pikachu cae al tercero, detrás incluso de Eevee, que no comparte ni una palabra. Ahí ves el límite del conteo: manda la letra, no el parentesco.

Referencias: [PokéAPI](https://pokeapi.co/docs/v2) · [LangChain](https://docs.langchain.com/oss/python/)

[← 08. Cómo evitar que una evolución quede cortada a la mitad](08-divisor-recursivo.md) · [Índice](index.md) · [10. Dos formas de medir parecido, dos maneras de contar →](10-comparar-embeddings.md)
