---
title: "Cómo poner a trabajar juntos al buscador y al modelo"
description: "Recuperar y responder son dos piezas separadas. Las unimos en una cadena que recibe una pregunta, arma el contexto con las fichas encontradas y cita las fuentes desde los metadatos."
tags:
  - langchain
  - pokeapi
---

[LangChain con PokéAPI](index.md) · Capítulo 14 de 23

El capítulo anterior dejó dos piezas sobre la mesa: un buscador que devuelve fichas y un modelo que escribe. Nunca trabajaron juntos. Si le preguntas al modelo por Bulbasaur sin darle nada, responde con lo que aprendió en su entrenamiento: puede acertar, puede inventar, y no hay forma de saber cuál de las dos cosas pasó.

RAG —recuperación aumentada por generación— es la respuesta: **busca primero, responde después, con el texto encontrado a la vista**. El modelo deja de ser una enciclopedia y pasa a ser un redactor que trabaja sobre documentos que tú le entregas. Sin esto, tu Pokédex no podría hablar de datos que cambian, ni de un catálogo privado, ni citar de dónde salió nada.

Instalación base. Configura el proveedor del chat y los embeddings en el `.env` de la raíz. Sin clave, la respuesta es simulada y empieza con `(demo)`. La PokéAPI requiere conexión a internet. [00. Preparar el laboratorio](00-preparar-laboratorio.md) · [Ver notebook en GitHub](https://github.com/JorgeMendezFredes/pokedex-tutorial-langchain/blob/main/aprendizaje/laboratorio/14-cadena-rag.ipynb)

## El operador que ya venías usando

`prompt | modelo | StrOutputParser()` apareció en el capítulo 2 sin que nos detuviéramos a explicarlo del todo. La idea: cada pieza es un `Runnable` con un método `invoke`, y `|` conecta la salida de una con la entrada de la siguiente. El prompt recibe un diccionario y devuelve mensajes; el modelo recibe mensajes y devuelve un `AIMessage`; el parser recibe ese mensaje y devuelve texto plano. `invoke` en la cadena recorre el circuito completo.

Por eso el orden importa: la tubería se lee de izquierda a derecha y cada eslabón cambia el tipo de lo que pasa.

## Armar una cadena de recuperación y respuesta

El retriever **no** está dentro de la cadena. Lo llamamos una vez, unimos los fragmentos y le pasamos el texto al prompt. Así conservamos los documentos y con ellos las URL. Si metiéramos el retriever en la tubería, la cadena devolvería solo la respuesta y perderíamos la evidencia.

```python
from langchain_core.prompts import ChatPromptTemplate
from langchain_core.output_parsers import StrOutputParser
from pokedex_langchain.laboratorio import almacen, chat

retriever = almacen().as_retriever(search_kwargs={"k": 2})
prompt = ChatPromptTemplate.from_messages([
    ("system", "Responde en español solo con el contexto. Si es insuficiente, dilo.\n{contexto}"),
    ("human", "{pregunta}"),
])
cadena = prompt | chat() | StrOutputParser()

pregunta = "¿De qué tipo es el Pokémon con un bulbo en el lomo?"
docs = retriever.invoke(pregunta)
contexto = "\n".join(doc.page_content for doc in docs)
print(cadena.invoke({"contexto": contexto, "pregunta": pregunta}))
print("Fuentes consultadas:", sorted({doc.metadata["source"] for doc in docs}))
```

La última línea no le pide nada al modelo: arma la lista de fuentes desde los metadatos. Un modelo puede escribir una URL que parece real y no existe; un metadato no.

## Qué deberías ver

```text
[modo demo] no hay clave de ningún proveedor: las respuestas y los vectores son simulados y no se llama a ningún servicio. Los datos de PokéAPI sí son reales.
(demo) Según el contexto, Bulbasaur es de tipo grass y poison.
Fuentes consultadas: ['https://pokeapi.co/api/v2/pokemon/bulbasaur/', 'https://pokeapi.co/api/v2/pokemon/charmander/']
```

Dos cosas que mirar. Primero, la respuesta repite `grass` y `poison` en inglés aunque el prompt pide español: la regla del modo demo busca el nombre y sus tipos dentro del contexto y arma la frase, sin leer la instrucción del sistema. Con clave, el modelo responde «Bulbasaur es de tipo planta y veneno» y, si el contexto no alcanza, lo dice.

Segundo, las fuentes incluyen a Charmander, que no respondió nada. La lista es lo que se recuperó, no lo que el modelo usó. Para una cita honesta hay que mostrar ambas cosas como lo que son.

**Pruébalo tú.** Pregunta por un ataque concreto, por ejemplo cuántos puntos de daño hace uno que no está en la ficha. En modo demo no esperes que reconozca el límite: la regla contesta con el tipo que encuentra en el texto. Con clave, ahí se ve si el modelo obedece la instrucción de admitir que le faltan datos.

## La pregunta incómoda: ¿para qué LangChain aquí?

Toda esta cadena se podría escribir sin LangChain, y conviene decirlo: `requests` para traer la ficha, un `f-string` para armar el prompt, y una llamada al SDK del proveedor. En unas veinte líneas está hecho.

Lo que agrega la librería no es magia, son tres cosas concretas: **composición** (`|` conecta piezas sin pegamento), **interfaz común** (un modelo, un retriever y una función se invocan igual, así que se reemplazan sin tocar el resto) y **abstracciones ya resueltas** (divisores, almacenes, agentes, memoria).

Con dos Pokémon y una pregunta, esas tres cosas sobran. Con quince fuentes, tres proveedores y un equipo de tres personas, dejan de sobrar. La regla honesta: si tu cadena tiene dos pasos y no va a crecer, no la metas en un framework.

Referencias: [PokéAPI](https://pokeapi.co/docs/v2) · [LangChain](https://docs.langchain.com/oss/python/) · [RAG](https://docs.langchain.com/oss/python/langchain/retrieval)

[← 13. El bibliotecario que trae justo las fichas que necesitas](13-retriever.md) · [Índice](index.md) · [15. Dos pasos para una misión o todas las fichas en un prompt →](15-secuencial-y-stuff.md)
