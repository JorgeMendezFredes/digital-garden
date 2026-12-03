---
title: "La misión del agente de la Pokédex"
description: "Con un agente dejas de escribir el bucle: el modelo decide cuándo consultar y cuántas veces. El hilo guarda los turnos, y las llamadas impresas muestran qué buscó de verdad."
tags:
  - langchain
  - pokeapi
---

[LangChain con PokéAPI](index.md) · Capítulo 21 de 23

Dos fichas y una comparación. En el capítulo anterior escribiste el bucle a mano: ejecutar, devolver, pedir de nuevo. Con dos Pokémon eso son dos vueltas y dos listas que mantener en orden.

Ahora la pregunta es «¿y qué habilidades tiene el primero?». Nadie dice Pikachu. El agente tiene que acordarse de que el primero era Pikachu, y de paso recordar que ya lo consultó.

Instalación base y una clave de un proveedor (OpenAI, DeepSeek u OpenRouter); sin clave, el cuaderno corre en modo demo. La PokéAPI requiere conexión a internet. [00. Preparar el laboratorio](00-preparar-laboratorio.md) · [Ver notebook en GitHub](https://github.com/JorgeMendezFredes/pokedex-tutorial-langchain/blob/main/aprendizaje/laboratorio/21-agente.ipynb)

## Lo que se deja de escribir

`create_agent` arma un grafo: modelo, herramientas, modelo otra vez, hasta que el modelo responde sin pedir nada. La decisión de consultar deja de estar en tu código y pasa al modelo. Tú entregas tres cosas: el modelo, las herramientas y la instrucción de sistema.

El `checkpointer` guarda el estado por hilo. Con el mismo `thread_id` en las dos llamadas, el segundo turno arrastra el primero. `recursion_limit` es el freno: corta si el agente encadena demasiados pasos sin cerrar.

```python
from langchain.agents import create_agent
from langgraph.checkpoint.memory import InMemorySaver
from pokedex_langchain.laboratorio import chat, herramientas

agente = create_agent(
    model=chat(), tools=herramientas(), checkpointer=InMemorySaver(),
    system_prompt="Responde en español. Usa PokéAPI para datos y cita las URL de las herramientas.",
)
config = {"configurable": {"thread_id": "comparacion"}, "recursion_limit": 15}
for pregunta in ("Compara el tipo de Pikachu con Bulbasaur.", "¿Y qué habilidades tiene el primero?"):
    salida = agente.invoke({"messages": [{"role": "user", "content": pregunta}]}, config=config)
    print(salida["messages"][-1].content)

for mensaje in salida["messages"]:
    if getattr(mensaje, "tool_calls", []):
        print(mensaje.tool_calls)
```

## Qué deberías ver

```text
[modo demo] no hay clave de ningún proveedor: las respuestas y los vectores son simulados y no se llama a ningún servicio. Los datos de PokéAPI sí son reales.
(demo) Con lo que devolvió la herramienta: {"nombre": "pikachu", "tipos": ["electric"], "habilidades": ["static", "lightning-rod"], "fuente": "https://pokeapi.co/api/v2/pokemon/pikachu/"}
(demo) Con lo que devolvió la herramienta: {"nombre": "pikachu", "tipos": ["electric"], "habilidades": ["static", "lightning-rod"], "fuente": "https://pokeapi.co/api/v2/pokemon/pikachu/"}
[{'name': 'consultar_ficha', 'args': {'nombre': 'pikachu'}, 'id': 'demo-1', 'type': 'tool_call'}]
[{'name': 'consultar_ficha', 'args': {'nombre': 'pikachu'}, 'id': 'demo-1', 'type': 'tool_call'}]
```

Tres cosas, y la primera es la que más importa.

**No hubo comparación.** En el primer turno el agente consultó Pikachu y nunca a Bulbasaur. La regla del demo mira solo la pregunta y toma el primer nombre que encuentra: pidió una ficha y se quedó con la primera mitad. La respuesta es correcta y responde otra cosa. Con un modelo real lo esperable es ver dos llamadas, una por Pokémon, porque el bucle se repite hasta juntar lo necesario.

**El segundo turno repite la misma ficha.** «El primero» no aparece en ninguna parte como nombre, así que la regla del demo cae en el Pokémon por defecto, Pikachu. Acertó de casualidad: no resolvió el pronombre, no leyó el historial. Con clave sí lo resuelve, porque los turnos anteriores viajan en el mensaje. Y como la ficha de Pikachu ya está en el hilo, puede contestar las habilidades sin volver a consultar, o consultar una vez si prefiere confirmar.

**Dos llamadas idénticas, con el mismo id.** Son una por turno: el estado del hilo acumula los mensajes de la conversación. El demo reutiliza `demo-1` para toda llamada, así que el `id` no sirve para separarlas. Con un proveedor real cada llamada trae su propio identificador.

Lo que cambió respecto del capítulo 20 no es el resultado: es quién decide. Antes la lista de llamadas estaba escrita por ti; ahora la escribe el modelo y el grafo la ejecuta sin preguntarte. Cuando decide mal, el error tiene la misma forma que un acierto.

**Pruébalo tú.** Cambia `thread_id` a `"sin-memoria"` y vuelve a correr. En demo las dos respuestas salen iguales, porque la regla no lee el historial. Lo que sí cambia es la lista final: aparece una sola llamada, la del último turno. La memoria no cambió lo que el demo dice; cambió lo que el agente tenía delante.

## Qué te llevas

Un agente son cuatro piezas: modelo, herramientas, bucle y estado. Lo que ganas es que la secuencia se arme sola según la pregunta. Lo que pierdes es leer cada paso sin mirar los mensajes: por eso el bucle final imprime las llamadas, y por eso conviene imprimirlas cuando algo sale raro.

Referencias: [PokéAPI](https://pokeapi.co/docs/v2) · [LangChain](https://docs.langchain.com/oss/python/)

[← 20. Tu Pokédex puede elegir qué herramienta usar](20-herramientas.md) · [Índice](index.md) · [22. Una Pokédex con un modelo que corre en tu computador →](22-falcon-local.md)
