---
title: "Tu Pokédex puede elegir qué herramienta usar"
description: "El modelo no consulta la API: devuelve una llamada con nombre y argumentos. Ejecutarla es tarea del código, y el dato recién aparece cuando la herramienta corre."
tags:
  - langchain
  - pokeapi
---

[LangChain con PokéAPI](index.md) · Capítulo 20 de 23

Preguntas «¿de qué tipo es Squirtle?» y el modelo no contesta. Devuelve una petición: usar `consultar_ficha`, con `nombre: "squirtle"`. Ni un tipo ni una frase. Una intención.

Desconcierta la primera vez, pero tiene sentido. El modelo no tiene red. Lo que tiene es un catálogo de herramientas, cada una con su nombre, su descripción y la forma de sus argumentos. Con eso decide cuál pedir. Ejecutarla es trabajo del código.

Instalación base y una clave de un proveedor (OpenAI, DeepSeek u OpenRouter); sin clave, el cuaderno corre en modo demo. La PokéAPI requiere conexión a internet. [00. Preparar el laboratorio](00-preparar-laboratorio.md) · [Ver notebook en GitHub](https://github.com/JorgeMendezFredes/pokedex-tutorial-langchain/blob/main/aprendizaje/laboratorio/20-herramientas.ipynb)

## Qué ve el modelo de una herramienta

`herramientas()` devuelve dos funciones marcadas con `@tool`: `consultar_ficha` y `consultar_evoluciones`. LangChain lee la firma y el docstring. El nombre es lo que el modelo escribe; la descripción es con lo que decide. No es decoración: la de fichas dice «tipos y habilidades», así que el modelo no la va a pedir para evoluciones.

`bind_tools` adjunta ese catálogo al modelo. No le da acceso a la API. Le da permiso para pedirla.

## Pedir la llamada

```python
from langchain_core.messages import HumanMessage, SystemMessage
from pokedex_langchain.laboratorio import chat, herramientas

tools = herramientas()
modelo = chat().bind_tools(tools)
mensajes = [
    SystemMessage(content="Para preguntar por tipos, llama a la herramienta de fichas."),
    HumanMessage(content="¿De qué tipo es Squirtle?"),
]
mensaje = modelo.invoke(mensajes)
print(mensaje.tool_calls)
```

## Qué deberías ver

```text
[modo demo] no hay clave de ningún proveedor: las respuestas y los vectores son simulados y no se llama a ningún servicio. Los datos de PokéAPI sí son reales.
[{'name': 'consultar_ficha', 'args': {'nombre': 'squirtle'}, 'id': 'demo-1', 'type': 'tool_call'}]
```

Fíjate en lo que **no** hay: `mensaje.content` viene vacío. El modelo no respondió, propuso. Tres campos importan: `name`, qué herramienta; `args`, los argumentos ya listos para pasarlos; `id`, el identificador con el que después se empareja la respuesta.

Nadie ejecutó nada. Ni el modelo ni LangChain: `invoke` devolvió la propuesta y se detuvo ahí.

## Ejecutarla y devolver la evidencia

```python
por_nombre = {herramienta.name: herramienta for herramienta in tools}
resultados = [por_nombre[llamada["name"]].invoke(llamada)
              for llamada in mensaje.tool_calls]
if resultados:
    respuesta = modelo.invoke([*mensajes, mensaje, *resultados])
    print(respuesta.content or respuesta.tool_calls)
else:
    print(mensaje.content)
```

El diccionario traduce de nombre a función. `invoke(llamada)` acepta el diccionario completo y usa su `args`. Cada resultado es un `ToolMessage` que apunta al `id` de la llamada que lo originó.

```text
(demo) Con lo que devolvió la herramienta: {"nombre": "squirtle", "tipos": ["water"], "habilidades": ["torrent", "rain-dish"], "fuente": "https://pokeapi.co/api/v2/pokemon/squirtle/"}
```

Ese JSON salió de PokéAPI, no del modelo. En demo, el modelo se limita a repetirlo con el prefijo `(demo)`. Con clave, lo más probable es que redacte algo como «Squirtle es de tipo agua, con las habilidades torrent y rain-dish», y la URL siga en el `ToolMessage` como respaldo.

Dos vueltas al modelo, un dato real. Ese es el patrón completo: pedir, ejecutar, devolver, redactar.

## Por qué el modelo no ejecuta solo

Porque no puede. `bind_tools` cambia lo que el modelo devuelve, no lo que el modelo alcanza. La ejecución pasa en tu proceso, con tus permisos y tu red.

Eso también es la defensa: la propuesta se revisa antes de correrla. Un `args` con `nombre: "squirtle"` es inofensivo; uno con una ruta del disco no lo sería.

**Pruébalo tú.** Cambia la pregunta por «¿A qué evoluciona Eevee?» y la instrucción del sistema por «Para evoluciones, llama a la herramienta de evoluciones». Imprime otra vez `mensaje.tool_calls`. El nombre pasa a `consultar_evoluciones` y el argumento cambia de `nombre` a `especie`: el modelo copia la forma que le dio la firma de la función.

## Dónde se vuelve incómodo

Una pregunta, una llamada. «Compara Pikachu con Bulbasaur» necesita dos, y alguien debe decidir cuántas, en qué orden y cuándo parar. Ese alguien es el agente del próximo capítulo.

Referencias: [PokéAPI](https://pokeapi.co/docs/v2) · [LangChain](https://docs.langchain.com/oss/python/)

[← 19. Probé cuatro formas de recordarle a la Pokédex lo que hablamos](19-comparar-memorias.md) · [Índice](index.md) · [21. La misión del agente de la Pokédex →](21-agente.md)
