---
title: "¿Leer las fichas una por una o repartir la pega?"
description: "Resumir las mismas fichas con Refine o con Map Reduce cambia cuántas llamadas haces, cuánto esperas y qué se pierde en el camino. El modo demo deja ver el cableado; la calidad del texto la pone el modelo."
tags:
  - langchain
  - pokeapi
---

[LangChain con PokéAPI](index.md) · Capítulo 16 de 23

En el capítulo 15 juntamos dos fichas en un prompt y la comparación salió en una sola llamada. Con dos cabe; con seiscientas, el texto no entra y el costo se vuelve absurdo.

Ahí aparecen dos estrategias para el mismo trabajo. **Refine** mantiene un borrador y lo actualiza ficha por ficha. **Map Reduce** resume cada ficha por su cuenta y después combina los resúmenes. Las dos sirven. Fallan distinto.

Instalación base y una clave de API para el modelo de chat (OpenAI, DeepSeek u OpenRouter). Sin clave, el laboratorio corre en **modo demo**: las respuestas se arman con reglas y empiezan con `(demo)`. La PokéAPI requiere conexión a internet. [00. Preparar el laboratorio](00-preparar-laboratorio.md) · [Ver notebook en GitHub](https://github.com/JorgeMendezFredes/pokedex-tutorial-langchain/blob/main/aprendizaje/laboratorio/16-refine-map-reduce.ipynb)

## Un borrador que se actualiza

Refine guarda un borrador en `resumen` y lo actualiza en cada vuelta. La primera llamada recibe «Aún no hay fichas» como previo. La segunda recibe lo que escribió la primera. La tercera, lo de la segunda.

Ese arrastre es la gracia y el costo: la tercera llamada ve el trabajo de las dos anteriores, así que corrige el tono y no repite datos. También arrastra todo el texto anterior en cada prompt, y no se puede paralelizar: la vuelta dos no empieza sin la uno.

```python
from langchain_core.prompts import PromptTemplate
from langchain_core.output_parsers import StrOutputParser
from pokedex_langchain.laboratorio import chat, documentos

docs = documentos()[:3]
modelo = chat()
refine = PromptTemplate.from_template(
    "Actualiza este resumen de tipos en español: {previo}\nNueva ficha: {ficha}"
) | modelo | StrOutputParser()

resumen = "Aún no hay fichas."
for doc in docs:
    resumen = refine.invoke({"previo": resumen, "ficha": doc.page_content})
print(resumen)
```

## Repartir y combinar

Map Reduce corta el problema en dos fases. Map corre una vez por ficha y no sabe de las otras. Reduce recibe solo esas líneas, no las fichas. Eso lo hace barato y paralelo —`max_concurrency=2`— y también lo hace miope: si una línea del map perdió un nombre, el reduce no tiene cómo recuperarlo.

```python
mapear = PromptTemplate.from_template(
    "Resume el nombre y los tipos de esta ficha en una línea: {ficha}"
) | modelo | StrOutputParser()
reducir = PromptTemplate.from_template(
    "Une estas líneas en una tabla en español, conservando todos los nombres:\n{lineas}"
) | modelo | StrOutputParser()
partes = mapear.batch([{"ficha": doc.page_content} for doc in docs], config={"max_concurrency": 2})
print(reducir.invoke({"lineas": "\n".join(partes)}))
```

## Qué deberías ver

En modo demo, la primera cadena imprime esto:

```text
[modo demo] no hay clave de ningún proveedor: las respuestas y los vectores son simulados y no se llama a ningún servicio. Los datos de PokéAPI sí son reales.
(demo) Según el contexto, Bulbasaur es de tipo grass y poison.
```

Y la segunda, esto:

```text
(demo) El contexto no trae los tipos de Bulbasaur.
```

Hay que decirlo: **el modo demo no resume**. No tiene una regla para eso: reconoce un nombre de Pokémon y devuelve sus tipos. Por eso la primera salida habla solo de Bulbasaur: la regla no acumula nada, y el borrador anterior no se usa. La segunda es más honesta todavía: el reduce recibió tres frases sin un campo `tipos`, así que avisa que le falta el dato.

No es un error del código: es el techo del simulador. Y separa dos cosas que se confunden: **la cadena mueve texto, no agrega criterio**. Con una clave, Refine devuelve un resumen que acumula las tres fichas y Map Reduce una tabla con tres filas. La calidad la pone el modelo; el cableado, la cadena.

Cuenta las llamadas: Refine hace **tres**, una por ficha; Map Reduce, **cuatro**: tres mapas y un reduce. La diferencia no es solo el total: es el orden. Tres en fila contra tres repartidos de a dos más un cierre.

## Cuál elegir

Refine conviene cuando el resumen tiene que sonar a una sola voz: un informe, un acta, la ficha de un paciente. Pagas latencia y un prompt que crece en cada vuelta.

Map Reduce conviene cuando hay volumen y las fichas son independientes: catálogos, reseñas, mil Pokémon. Ganas paralelismo y un prompt final acotado. Pierdes las relaciones entre fichas y cualquier detalle que el map no haya guardado.

**Pruébalo tú.** Cambia `documentos()[:3]` por `documentos()` y corre otra vez. En demo la última línea seguirá hablando de Bulbasaur: la regla no cambia con el tamaño. Con clave, cuenta cuántos de los seis nombres sobreviven: esa es la prueba de cobertura, no el número de llamadas.

Esto se decide por pregunta, no por gusto. Si tu resumen semanal cubre cinco documentos, Refine te da un texto que se lee de corrido. Si cubre quinientos, Map Reduce es la única opción que termina a tiempo. En los dos casos, el dato que no entró en la primera pasada no aparece al final.

Referencias: [PokéAPI](https://pokeapi.co/docs/v2) · [LangChain](https://docs.langchain.com/oss/python/)

[← 15. Dos pasos para una misión o todas las fichas en un prompt](15-secuencial-y-stuff.md) · [Índice](index.md) · [17. Un episodio Pokémon escrito en dos pasos →](17-laboratorio-secuencial.md)
