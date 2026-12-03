---
title: "Dos formas de medir parecido, dos maneras de contar"
description: "Un ranking por parecido depende de cómo se mide el parecido. Probamos dos configuraciones sobre el mismo corpus y comparamos posiciones dentro de cada ranking."
tags:
  - langchain
  - pokeapi
---

[LangChain con PokéAPI](index.md) · Capítulo 10 de 23

Hasta ahora usamos un solo buscador y confiamos en el orden que devolvía. Este capítulo hace algo más incómodo y más útil: preguntar **de qué depende ese orden**.

La respuesta corta: depende de cómo se convierte el texto en números. Cambia la forma de contar y el ranking puede cambiar. Y no existe «el mejor» en abstracto: existe el que sirve para tu pregunta.

Instalación base. Con la API de OpenAI se comparan dos de sus modelos de embeddings. Con cualquier otra configuración, se comparan dos formas de contar palabras. [00. Preparar el laboratorio](00-preparar-laboratorio.md) · [Ver notebook en GitHub](https://github.com/JorgeMendezFredes/pokedex-tutorial-langchain/blob/main/aprendizaje/laboratorio/10-comparar-embeddings.ipynb)

## El experimento

Un almacén por configuración, la misma consulta para todos, y medimos dos cosas: cuántas dimensiones tiene el vector y qué tres Pokémon quedan arriba.

```python
import os

from langchain_core.vectorstores import InMemoryVectorStore

from pokedex_langchain.laboratorio import EmbeddingsDemo, documentos, modo

docs = documentos()
pista = "roedor eléctrico parecido a Pikachu"

if modo() == "openai" and os.getenv("OPENAI_BASE_URL", "").rstrip("/") == "https://api.openai.com/v1":
    from langchain_openai import OpenAIEmbeddings

    modelos = {nombre: OpenAIEmbeddings(model=nombre)
               for nombre in ("text-embedding-3-small", "text-embedding-3-large")}
    print("Comparando dos modelos reales de OpenAI.")
else:
    modelos = {"bolsa de palabras": EmbeddingsDemo(),
               "sin palabras vacías": EmbeddingsDemo(sin_vacias=True)}
    print("Comparando dos formas de contar palabras con embeddings locales.")

for nombre, modelo in modelos.items():
    store = InMemoryVectorStore(modelo)
    store.add_documents(docs)
    vector = modelo.embed_query(pista)
    top = store.similarity_search_by_vector(vector, k=3)
    print(f"{nombre:22} {len(vector):5} dims  ->  "
          + ", ".join(doc.metadata["nombre"] for doc in top))
```

## Qué deberías ver

Con los dos modelos de OpenAI: 1536 y 3072 dimensiones, y rankings que se parecen mucho. Los dos entienden que «roedor eléctrico» apunta a Pikachu y Raichu aunque la palabra «roedor» no esté en la ficha de Pikachu.

Con los embeddings locales, ambas configuraciones tienen la misma cantidad de dimensiones. La segunda ignora palabras como «de», «la» o «que», así que el parecido se concentra en las palabras que distinguen. Con la pista de este capítulo y estas seis fichas, el orden sale **idéntico** en las dos (`raichu, eevee, pikachu` arriba). La diferencia aparece con otras pistas. Con «Pokémon de tipo agua que vive en el mar», la primera configuración pone a Squirtle primero y la segunda a Raichu.

Ese contraste es la lección. Un modelo neuronal aprendió que «roedor» y «ratón» se parecen; la bolsa de palabras solo ve coincidencias literales. Las dos cosas sirven, pero para problemas distintos.

## Por qué cada modelo vive en su propio mapa

Un vector no significa nada solo: significa algo **respecto de los demás vectores del mismo modelo**. Comparar la posición de Pikachu en `small` con su posición en `large` no tiene sentido, porque cada uno usa ejes distintos. Lo que sí se compara es el orden: qué queda primero en cada ranking.

**Pruébalo tú.** Usa una pista ambigua («Pokémon rojo») y anota el orden en cada configuración. Después piensa cuál de las dos te habría servido si el usuario no recuerda el nombre.

## Cuándo esto importa en un proyecto real

Cuando elijas embeddings estarás eligiendo el diccionario con el que tu sistema entiende a los usuarios. Un cambio de modelo cambia los resultados, el costo y la latencia. Por eso conviene medir con consultas reales antes de decidir, y no solo mirar la tabla de precios.

Referencias: [PokéAPI](https://pokeapi.co/docs/v2) · [LangChain](https://docs.langchain.com/oss/python/)

[← 09. Buscar un Pokémon cuando se te olvidó el nombre](09-embeddings.md) · [Índice](index.md) · [11. La biblioteca Pokémon que busca por similitud](11-almacen-vectorial.md) →
