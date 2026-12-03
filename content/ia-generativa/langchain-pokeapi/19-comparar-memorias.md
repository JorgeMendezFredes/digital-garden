---
title: "Probé cuatro formas de recordarle a la Pokédex lo que hablamos"
description: "Cuatro políticas sobre el mismo historial: completo y resumen conservan el dato; ventana y tokens lo pierden. Lo que decide no es cuántos mensajes guardas, sino si el dato sobrevivió."
tags:
  - langchain
  - pokeapi
---

[LangChain con PokéAPI](index.md) · Capítulo 19 de 23

Hay una intuición cómoda: mientras más historial, mejor. Y funciona hasta que la conversación crece. Ahí empiezas a recortar, y el recorte tiene un costo que no se ve en el contador de mensajes.

El laboratorio toma una conversación de ocho mensajes y la somete a cuatro políticas. La pregunta final es siempre la misma: «¿Cuál dije que era mi Pokémon favorito?». El dato está en el primer mensaje. Esa posición lo decide todo.

Instalación base y una clave de API para el modelo de chat (OpenAI, DeepSeek u OpenRouter). Sin clave, el laboratorio corre en **modo demo**: las respuestas se arman con reglas y empiezan con `(demo)`. La PokéAPI requiere conexión a internet. [00. Preparar el laboratorio](00-preparar-laboratorio.md) · [Ver notebook en GitHub](https://github.com/JorgeMendezFredes/pokedex-tutorial-langchain/blob/main/aprendizaje/laboratorio/19-comparar-memorias.ipynb)

## Cuatro políticas, un dato

El historial: el usuario dice que su favorito es Eevee; el asistente acepta; después preguntan por Bulbasaur, Charmander y Squirtle, y el asistente contesta cada tipo.

- `completo` guarda los ocho mensajes.
- `ventana` guarda los dos últimos.
- `tokens` recorta por tamaño aproximado, con `max_tokens=45`, desde el final y empezando en un turno humano.
- `resumen` reemplaza todo por un mensaje que condensa la conversación.

El resumen se produce antes, con una llamada extra: es parte del costo de la política, no un detalle.

El notebook trae, antes de este bloque, una celda de calentamiento con el mismo historial reducido a cuatro mensajes y `max_tokens=32`. No imprime nada: repite la preparación sobre un historial corto. Los números y las respuestas que cuentan son los de este bloque, con ocho mensajes y `max_tokens=45`.

```python
from langchain_core.messages import (
    AIMessage, HumanMessage, SystemMessage, trim_messages,
)
from langchain_core.messages.utils import count_tokens_approximately
from pokedex_langchain.laboratorio import chat

historial = [
    HumanMessage(content="Mi Pokémon favorito es Eevee. Recuérdalo."),
    AIMessage(content="De acuerdo."),
    HumanMessage(content="Antes, hablemos de los tipos de Bulbasaur."),
    AIMessage(content="Bulbasaur es de tipo planta y veneno."),
    HumanMessage(content="¿Y Charmander?"),
    AIMessage(content="Charmander es de tipo fuego."),
    HumanMessage(content="¿Y Squirtle?"),
    AIMessage(content="Squirtle es de tipo agua."),
]
modelo = chat()
comprimido = modelo.invoke([
    SystemMessage(content="Resume la conversación y conserva el Pokémon favorito."),
    *historial,
]).content
variantes = {
    "completo": historial,
    "ventana": historial[-2:],
    "tokens": trim_messages(historial, max_tokens=45,
                           token_counter=count_tokens_approximately,
                           strategy="last", start_on="human"),
    "resumen": [SystemMessage(content=f"Resumen previo: {comprimido}")],
}

print("Mensajes que ve el modelo en cada estrategia:")
for nombre, mensajes in variantes.items():
    print(f"  {nombre:8} {len(mensajes)} mensajes")

print()
for nombre, mensajes in variantes.items():
    respuesta = modelo.invoke([
        SystemMessage(content="Responde en español. Si falta el dato, dilo."),
        *mensajes,
        HumanMessage(content="¿Cuál dije que era mi Pokémon favorito?"),
    ])
    print(nombre, len(mensajes), respuesta.content)
```

## Qué deberías ver

```text
Mensajes que ve el modelo en cada estrategia:
  completo 8 mensajes
  ventana  2 mensajes
  tokens   4 mensajes
  resumen  1 mensajes

completo 8 (demo) Dijiste que tu Pokémon favorito es eevee.
ventana 2 (demo) No encuentro en la conversación que me hayas dicho tu Pokémon favorito.
tokens 4 (demo) No encuentro en la conversación que me hayas dicho tu Pokémon favorito.
resumen 1 (demo) Dijiste que tu Pokémon favorito es eevee.
```

Cuatro políticas, dos resultados. Las que conservan el dato lo conservan por razones distintas: `completo` porque no corta nada (y por eso crece sin límite y se paga entero cada turno), `resumen` porque alguien decidió de antemano que el favorito era importante.

Y las que lo pierden lo pierden por la misma: el dato estaba en el mensaje más viejo, y las dos políticas cortan por el final. **Ventana y tokens no son dos políticas distintas aquí**: son la misma regla con otro criterio de medida.

Ese es el hallazgo del capítulo, y no es el que uno espera. No se trata de elegir la política más sofisticada, sino de saber **dónde está el dato que no puedes perder**.

## La pregunta de diseño

Si tuvieras que atender a un cliente por chat durante una hora, ¿qué guardarías? No la conversación completa: lo que el cliente declaró como importante. Un resumen escrito a propósito conserva eso; una ventana de dos mensajes no.

Por eso muchos sistemas combinan dos cosas: una ventana para el tono reciente y un resumen persistente para los hechos. El capítulo siguiente usa ese hilo con un agente.

**Pruébalo tú.** Cambia `max_tokens` a 90 y mira cuántos mensajes entran con `tokens`. Después baja a 20. ¿En qué punto deja de alcanzar? Después mueve el dato del favorito al último mensaje y repite: ahora la ventana lo conserva y el resumen probablemente también.

## Un detalle de costo

`count_tokens_approximately` estima sin llamar a nadie: sirve para decidir, no para facturar. El número real de tokens lo cobra el proveedor con su tokenizador, y cambia entre modelos. Si el presupuesto importa, mide con el tokenizador del modelo que uses.

Referencias: [PokéAPI](https://pokeapi.co/docs/v2) · [Memoria de corto plazo](https://docs.langchain.com/oss/python/langchain/short-term-memory)

[← 18. ¿Y cuándo evoluciona? Cómo sabe la Pokédex de quién hablas](18-memory.md) · [Índice](index.md) · [20. Tu Pokédex puede elegir qué herramienta usar](20-herramientas.md) →
