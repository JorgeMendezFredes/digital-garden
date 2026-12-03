---
title: "El bibliotecario que trae justo las fichas que necesitas"
description: "El almacén sabe buscar, pero la cadena no debería saber cómo. El retriever reduce la búsqueda a una interfaz: recibe una pregunta y devuelve documentos listos para citar."
tags:
  - langchain
  - pokeapi
---

[LangChain con PokéAPI](index.md) · Capítulo 13 de 23

Imagina que contratas a alguien para que te busque material en una biblioteca. No le explicas cómo están ordenados los estantes: le pides «lo que hable de esto» y te trae papeles. Si mañana cambian los estantes, tu forma de pedir sigue igual.

Una aclaración para quien venga del capítulo anterior: aquí volvemos al corpus de seis fichas de `documentos()`. El índice del capítulo 12 era una prueba de ingesta —un PDF y un TXT— no la biblioteca de la Pokédex, así que no se reutiliza.

El retriever es esa persona. Hasta ahora llamábamos al almacén directamente, y eso está bien mientras haya un solo almacén. Cuando el proyecto tiene tres —fichas, PDFs, una base de datos— la cadena no puede depender de las particularidades de cada uno. Necesita una interfaz común.

Instalación base. Para usar embeddings de un proveedor, configura su clave en el `.env` de la raíz. Sin clave, los vectores son simulados y el aviso lo dice. La PokéAPI requiere conexión a internet. [00. Preparar el laboratorio](00-preparar-laboratorio.md) · [Ver notebook en GitHub](https://github.com/JorgeMendezFredes/pokedex-tutorial-langchain/blob/main/aprendizaje/laboratorio/13-retriever.ipynb)

## Recuperar contexto

`as_retriever` envuelve el almacén. `k` viaja en `search_kwargs` porque es una opción de la búsqueda, no de la interfaz. El método es `invoke`, igual que en un prompt o en un modelo: un retriever también es un `Runnable`, y por eso se puede encadenar con `|`.

```python
from pokedex_langchain.laboratorio import almacen

retriever = almacen().as_retriever(search_kwargs={"k": 2})
docs = retriever.invoke("el Pokémon con un bulbo en el lomo")
for doc in docs:
    print(doc.page_content)
    print(doc.metadata["source"])
```

Los documentos llegan completos: texto y metadatos. La fuente viaja con el fragmento, así que más adelante se puede mostrar sin preguntarle al modelo de dónde lo sacó.

## Qué deberías ver

```text
[modo demo] no hay clave de ningún proveedor: las respuestas y los vectores son simulados y no se llama a ningún servicio. Los datos de PokéAPI sí son reales.
Pokémon con un bulbo en el lomo. Datos de la ficha: {"nombre": "bulbasaur", "tipos": ["grass", "poison"], "habilidades": ["overgrow", "chlorophyll"]}
https://pokeapi.co/api/v2/pokemon/bulbasaur/
Pokémon con una llama en la cola. Datos de la ficha: {"nombre": "charmander", "tipos": ["fire"], "habilidades": ["blaze", "solar-power"]}
https://pokeapi.co/api/v2/pokemon/charmander/
```

El primer documento es Bulbasaur, y en modo demo acierta por una razón poco elegante: la consulta es casi la misma frase que su descripción. La bolsa de palabras no tuvo que entender nada.

El segundo resultado es la parte incómoda. Charmander no tiene bulbo ni tiene nada que ver con la pregunta: aparece porque pediste dos y el almacén cumple. **Un retriever no dice «no encontré»**; devuelve los k más cercanos, aunque estén lejos. Con clave el orden puede mejorar, pero el comportamiento de rellenar hasta k es el mismo.

Eso tiene una consecuencia directa para el capítulo siguiente: si el contexto recuperado no sirve, la respuesta va a salir mal o inventada, y el modelo no siempre lo va a notar. Por eso el prompt de RAG incluye la instrucción de decir cuándo falta información.

## Por qué esta capa y no el almacén directo

Porque el resto del sistema no necesita saber si buscas en vectores, en texto completo o en un buscador web. Cambiar `as_retriever()` por otro recuperador no obliga a tocar el prompt ni el modelo. Esa es la diferencia entre un prototipo que funciona con un proveedor y un sistema que aguanta cambiar de proveedor.

Es también el lugar donde se agregan las mejoras que suenan caras y son configurables: filtrar por tipo, subir `k`, exigir un puntaje mínimo o combinar búsqueda literal con semántica.

**Pruébalo tú.** Pregunta por un Pokémon que no esté en el corpus, por ejemplo Mewtwo. Vas a recibir dos fichas igual. Anota cuál sería la evidencia que falta para responder y compárala con lo que llegó: ahí se ve por qué la respuesta debe apoyarse en las fuentes y no en lo que el modelo «recuerde».

Referencias: [PokéAPI](https://pokeapi.co/docs/v2) · [Retrievers](https://docs.langchain.com/oss/python/langchain/retrieval)

[← 12. Del JSON de PokéAPI a una búsqueda semántica](12-ingesta-semantica.md) · [Índice](index.md) · [14. Cómo poner a trabajar juntos al buscador y al modelo →](14-cadena-rag.md)
