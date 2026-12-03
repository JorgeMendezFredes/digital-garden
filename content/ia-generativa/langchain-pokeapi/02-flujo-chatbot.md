---
title: "De una pregunta a una respuesta de la Pokédex"
description: "El modelo no necesita la ficha completa: necesita los tipos y una regla. Un prompt de dos partes convierte esos datos en una respuesta en español, y deja ver qué pasa cuando el contexto falta."
tags:
  - langchain
  - pokeapi
---

[LangChain con PokéAPI](index.md) · Capítulo 2 de 23

Preguntas «¿de qué tipo es Bulbasaur?» y un modelo sin contexto acierta: ese dato aparece mil veces en cualquier texto de entrenamiento. La pregunta se pone interesante con una especie recién anunciada, donde el modelo contesta con la misma seguridad y sin ningún dato.

La diferencia no está en el modelo. Está en lo que le pusiste delante.

Instalación base. La clave para el modelo de chat se configura en el `.env` de la raíz. La PokéAPI requiere conexión a internet. [00. Preparar el laboratorio](00-preparar-laboratorio.md) · [Ver notebook en GitHub](https://github.com/JorgeMendezFredes/pokedex-tutorial-langchain/blob/main/aprendizaje/laboratorio/02-flujo-chatbot.ipynb)

## Elegir qué parte de la ficha ve el modelo

El JSON de PokéAPI trae sprites, sonidos, versiones de juego y estadísticas. Para esta pregunta, casi todo eso es ruido. El laboratorio reduce la ficha a cuatro campos y conserva la URL de origen.

```python
from pokedex_langchain.laboratorio import ficha

datos = ficha("bulbasaur")
print(datos["tipos"])
```

Con eso ya hay algo que el modelo no puede inventar.

## El prompt tiene dos partes

`ChatPromptTemplate` separa la regla del sistema de la pregunta del usuario. Las llaves `{tipos}` y `{pregunta}` son huecos: se rellenan en el `invoke`, no al construir la plantilla. La frase «usa solo estos tipos» es la que convierte al modelo en presentador de datos en vez de fuente.

El `|` encadena las tres piezas. `StrOutputParser` saca el texto del objeto que devuelve el modelo; sin él tendrías un `AIMessage` con metadatos, cómodo para depurar y molesto para imprimir.

```python
from langchain_core.prompts import ChatPromptTemplate
from langchain_core.output_parsers import StrOutputParser
from pokedex_langchain.laboratorio import chat

prompt = ChatPromptTemplate.from_messages([
    ("system", "Responde en español usando solo estos tipos: {tipos}."),
    ("human", "{pregunta}"),
])
flujo = prompt | chat() | StrOutputParser()
print(flujo.invoke({"tipos": ", ".join(datos["tipos"]),
                   "pregunta": "¿De qué tipo es Bulbasaur?"}))
```

## Qué deberías ver

```text
['grass', 'poison']

[modo demo] no hay clave de ningún proveedor: las respuestas y los vectores son simulados y no se llama a ningún servicio. Los datos de PokéAPI sí son reales.
(demo) Según el contexto, Bulbasaur es de tipo grass y poison.
```

La primera línea es un dato real de la API: los identificadores en inglés, tal como los guarda PokéAPI.

La última línea depende del modelo. Sin clave, el laboratorio funciona en modo demo: responde con reglas simples y lo avisa con el prefijo `(demo)`. Por eso repite «grass y poison» en vez de traducirlos a planta y veneno. Con un proveedor configurado, esa línea la escribe el modelo y lo más probable es que diga «planta y veneno». El mecanismo es el mismo; cambia quién redacta.

## Cuando el contexto falta

Vacié `{tipos}` a propósito, en modo demo, para ver qué hace el flujo. La respuesta cambió a «El contexto no trae los tipos de Bulbasaur». Ese es el comportamiento que quieres: el sistema declara que le falta el dato en vez de rellenarlo.

Con un modelo real el fallo es más silencioso: contesta igual, desde su memoria, y nada en la respuesta indica de dónde salió. De ahí la instrucción explícita y, más adelante en la serie, la costumbre de arrastrar la fuente junto al dato.

**Pruébalo tú.** Pregunta por la altura. La ficha no la trae, así que no hay dato que citar. Después sácala de la misma URL con `get_json(datos["fuente"])["height"] / 10` —PokéAPI la entrega en decímetros, Bulbasaur mide 0,7 m— y pásala en el prompt: con clave, la respuesta cambia; en demo, compruebas que el número ya viaja en la instrucción. Lo que mejoró fue el dato, no el modelo.

Referencias: [PokéAPI](https://pokeapi.co/docs/v2) · [LangChain](https://docs.langchain.com/oss/python/)

[← 01. ¿Y si mi Pokédex pudiera conversar?](01-reto-eevee.md) · [Índice](index.md) · [03. De texto libre a una ficha Pokémon →](03-salida-estructurada.md)
