---
title: "La biblioteca Pokémon que busca por similitud"
description: "Comparar seis fichas a mano se puede; con seis mil, no. Un almacén vectorial guarda los vectores junto al texto y devuelve las coincidencias con puntaje y fuente en una sola llamada."
tags:
  - langchain
  - pokeapi
---

[LangChain con PokéAPI](index.md) · Capítulo 11 de 23

En el capítulo anterior calculamos cosenos uno por uno, con un `for`. Con seis fichas eso se lee bien y enseña cómo funciona el ranking. Con seis mil, el `for` sigue corriendo, pero te devuelve números sueltos: sabes que el tercer puntaje es 0.28 y no de qué Pokémon es ni de dónde salió. Y cada consulta vuelve a recorrer la lista entera.

Un almacén vectorial resuelve exactamente eso. Guarda tres cosas juntas: el vector, el texto original y los metadatos. Y ofrece una sola operación: **dame los k documentos más parecidos a esta consulta**.

Sin él tendrías que mantener tú la lista de vectores, el cálculo del coseno, el ordenamiento y la procedencia de cada resultado. Es la clase de código que funciona en el notebook y falla en producción.

Instalación base. Para usar embeddings de un proveedor, configura su clave en el `.env` de la raíz. Sin clave, los vectores son simulados y el aviso lo dice. La PokéAPI requiere conexión a internet. [00. Preparar el laboratorio](00-preparar-laboratorio.md) · [Ver notebook en GitHub](https://github.com/JorgeMendezFredes/pokedex-tutorial-langchain/blob/main/aprendizaje/laboratorio/11-almacen-vectorial.ipynb)

## Indexar fichas con metadatos

`add_documents` vectoriza y guarda cada documento con su `page_content` y su `metadata`. La búsqueda devuelve pares `(documento, puntaje)`, así que puedes leer el texto y citar la fuente sin volver a la API.

```python
from langchain_core.vectorstores import InMemoryVectorStore
from pokedex_langchain.laboratorio import documentos, embeddings

store = InMemoryVectorStore(embeddings())
store.add_documents(documentos())
for doc, score in store.similarity_search_with_score("una llama en la cola", k=2):
    print(doc.metadata["nombre"], round(score, 3), doc.metadata["source"])
```

Este índice vive en la memoria del kernel: si reinicias, se pierde y hay que volver a indexar. Para el laboratorio alcanza; en un proyecto real cambiarías `InMemoryVectorStore` por uno persistente sin tocar el resto del código.

## Qué deberías ver

```text
[modo demo] no hay clave de ningún proveedor: las respuestas y los vectores son simulados y no se llama a ningún servicio. Los datos de PokéAPI sí son reales.
charmander 0.56 https://pokeapi.co/api/v2/pokemon/charmander/
bulbasaur 0.28 https://pokeapi.co/api/v2/pokemon/bulbasaur/
```

Charmander gana con 0.56 porque su ficha comparte «llama» y «cola» con la consulta; Bulbasaur queda segundo con la mitad del puntaje, por palabras sueltas. En modo demo el ranking es literal, como en el capítulo 9. Con clave, el parecido no dependería de repetir «llama».

Fíjate en el número: **0.56 no es un porcentaje de acierto**. En este almacén el puntaje es similitud, así que más alto es más cerca. Otros almacenes devuelven distancia, donde más bajo es mejor; confundir la escala invierte el ranking sin avisar.

Y fíjate en lo que acompaña al puntaje: el nombre y la URL. Eso es lo que después permite decir «esto salió de la ficha de Charmander» en vez de pedirle al modelo que recuerde de dónde lo sacó.

## Por qué no basta con el texto

Podrías guardar solo los vectores y una tabla aparte con los textos. Funciona hasta que necesitas filtrar («solo tipo agua»), borrar una ficha o reconstruir una cita. Almacén + metadatos mantienen esas tres piezas sincronizadas, que es la parte aburrida y la que más se rompe cuando la armas a mano.

**Pruébalo tú.** Compara `k=1` y `k=4` con la misma consulta. Con `k=4` recibes cuatro documentos, hable o no de llamas: el almacén no tiene umbral, solo un número pedido. Para una pregunta de un solo dato, 1 o 2 fichas bastan; cada extra es texto que el modelo tiene que ignorar.

Referencias: [PokéAPI](https://pokeapi.co/docs/v2) · [LangChain](https://docs.langchain.com/oss/python/)

[← 10. Dos formas de medir parecido, dos maneras de contar](10-comparar-embeddings.md) · [Índice](index.md) · [12. Del JSON de PokéAPI a una búsqueda semántica →](12-ingesta-semantica.md)
