---
title: "Un episodio Pokémon escrito en dos pasos"
description: "Dos prompts encadenados: la sinopsis alimenta la escena. Lo que el primer paso no escribió, el segundo no lo puede recuperar, y la fuente hay que guardarla aparte."
tags:
  - langchain
  - pokeapi
---

[LangChain con PokéAPI](index.md) · Capítulo 17 de 23

Una sinopsis no es un resumen. Un resumen comprime datos; una sinopsis inventa una situación y conserva los datos que importan. Ahí un modelo se equivoca sin avisar: mezcla lo que leyó con lo que imaginó, y las dos cosas suenan igual.

El laboratorio lo separa en dos pasos. Primero, una sinopsis de 30 a 50 palabras sobre un tema, con la ficha de Eevee como material. Después, una escena breve construida a partir de esa sinopsis. La pregunta del capítulo: ¿qué información cruza del paso uno al dos?

Instalación base y una clave de API para el modelo de chat (OpenAI, DeepSeek u OpenRouter). Sin clave, el laboratorio corre en **modo demo**: las respuestas se arman con reglas y empiezan con `(demo)`. La PokéAPI requiere conexión a internet. [00. Preparar el laboratorio](00-preparar-laboratorio.md) · [Ver notebook en GitHub](https://github.com/JorgeMendezFredes/pokedex-tutorial-langchain/blob/main/aprendizaje/laboratorio/17-laboratorio-secuencial.ipynb)

## Lo que viaja entre pasos

El segundo prompt no recibe la ficha: recibe `sinopsis`, un string. Todo lo que la escena sepa de Eevee tiene que estar en ese texto. Si la sinopsis olvidó el tipo normal, la escena no lo puede recuperar: no tiene la URL ni permiso para consultar la API.

Por eso el primer prompt lleva `json.dumps(datos)`: mete la ficha completa —nombre, tipos, habilidades y fuente— en el texto. No es elegancia, es asegurar que el material esté disponible en el único lugar donde el modelo mira.

```python
import json
from langchain_core.prompts import PromptTemplate
from langchain_core.output_parsers import StrOutputParser
from pokedex_langchain.laboratorio import ficha, chat

datos = ficha("eevee")
modelo = chat()
plan = PromptTemplate.from_template(
    "Escribe una sinopsis original de 30 a 50 palabras sobre {tema}. "
    "Conserva los datos de esta ficha: {ficha}"
) | modelo | StrOutputParser()
sinopsis = plan.invoke({"tema": "una exploración nocturna", "ficha": json.dumps(datos)})
print(sinopsis)
```

## El segundo paso hereda el texto, no los datos

`StrOutputParser` ya convirtió la respuesta en string. La cadena no guarda el `AIMessage` ni la ficha: solo el texto. El segundo prompt lo toma como variable y escribe encima.

```python
escena = PromptTemplate.from_template(
    "A partir de esta sinopsis, escribe una escena breve de ficción con dos intervenciones:\n{sinopsis}"
) | modelo | StrOutputParser()
print(escena.invoke({"sinopsis": sinopsis}))
print("Ficha original:", datos["fuente"])
```

## Qué deberías ver

En modo demo, el primer paso imprime esto:

```text
[modo demo] no hay clave de ningún proveedor: las respuestas y los vectores son simulados y no se llama a ningún servicio. Los datos de PokéAPI sí son reales.
(demo) Según el contexto, Eevee es de tipo normal.
```

Y el segundo, esto:

```text
(demo) El contexto no trae los tipos de Eevee.
Ficha original: https://pokeapi.co/api/v2/pokemon/eevee/
```

El modo demo no escribe ficción: no tiene regla para inventar una sinopsis ni una escena. Reconoce a Eevee en el contexto y devuelve sus tipos. La segunda línea es la interesante: el paso dos recibió el texto del paso uno —por eso sabe que se habla de Eevee— pero no encontró un campo de tipos, así que lo dijo. Ahí se ve el contrato: **el segundo paso ve exactamente lo que imprimió el primero, nada más**.

La última línea no viene de la cadena. Sale de `datos["fuente"]`, que guardamos en Python antes de empezar. Esa es la única pieza de trazabilidad que sobrevive cuando el texto se vuelve ficción: el dato de dónde salió el material. Con una clave verías una sinopsis de 30 a 50 palabras y una escena con dos intervenciones; la URL seguiría siendo la misma, porque no depende del modelo.

## El riesgo que no se ve

Cuando el modelo sí escribe, el peligro no es que invente: es que invente con la misma voz que los datos. Una sinopsis que dice «Eevee evoluciona con una piedra de agua» suena igual de convincente que una que dice «Eevee es de tipo normal», y la escena va a tratar las dos como canon. El paso dos no arregla nada: amplifica lo que recibió.

**Pruébalo tú.** Cambia el tema por `"una tormenta en el bosque"` y vuelve a correr. En demo la salida no se mueve, porque la regla no mira el tema; eso te confirma que estás viendo el simulador y no al modelo. Con clave, compara las dos sinopsis: fíjate si el tipo normal sigue ahí o si la ambientación se lo comió.

En un proyecto real —un canal de videos, un boletín, un podcast— esta cadena es la base de un guion: sinopsis, luego escena, luego voces. La regla que la mantiene honesta es la de acá: la fuente se guarda aparte y se imprime al final, aunque el texto ya no la mencione.

Referencias: [PokéAPI](https://pokeapi.co/docs/v2) · [LangChain](https://docs.langchain.com/oss/python/)

[← 16. ¿Leer las fichas una por una o repartir la pega?](16-refine-map-reduce.md) · [Índice](index.md) · [18. ¿Y cuándo evoluciona? Cómo sabe la Pokédex de quién hablas →](18-memory.md)
