---
title: "¿Y cuándo evoluciona? Cómo sabe la Pokédex de quién hablas"
description: "El mismo system prompt y la misma pregunta: sin historial la Pokédex pide la especie, con historial responde por Eevee. La diferencia está en la lista de mensajes, no en la instrucción."
tags:
  - langchain
  - pokeapi
---

[LangChain con PokéAPI](index.md) · Capítulo 18 de 23

Dos personas conversando:

—Hablemos de Eevee.
—Claro.
—¿Y cuándo evoluciona?

Nadie pregunta «¿quién?». El referente está en el turno anterior. Un modelo no tiene ese turno: cada `invoke` es una llamada nueva, y lo único que existe es la lista de mensajes que le pasas.

Instalación base y una clave de API para el modelo de chat (OpenAI, DeepSeek u OpenRouter). Sin clave, el laboratorio corre en **modo demo**: las respuestas se arman con reglas y empiezan con `(demo)`. La PokéAPI requiere conexión a internet. [00. Preparar el laboratorio](00-preparar-laboratorio.md) · [Ver notebook en GitHub](https://github.com/JorgeMendezFredes/pokedex-tutorial-langchain/blob/main/aprendizaje/laboratorio/18-memory.ipynb)

## El system prompt no es memoria

El impulso natural es arreglarlo con instrucciones: «si no está claro de qué Pokémon hablan, pídelo». Eso es lo que hace el system prompt de este ejemplo, y no alcanza. Una instrucción dice **cómo** responder; no dice **de quién** se está hablando.

Fíjate en el detalle que hace válido el experimento: el system prompt es idéntico en las dos llamadas y **no nombra a ningún Pokémon**. Si dijera «Eevee tiene varias ramas», la pregunta «sola» ya traería el referente escondido y no habría nada que comparar.

```python
from langchain_core.messages import AIMessage, HumanMessage, SystemMessage
from pokedex_langchain.laboratorio import chat, evolucion

arbol = evolucion("eevee")
ramas = sorted(r["destino"] for r in arbol["ramas"] if r["origen"] == "eevee")

# El sistema no dice de qué Pokémon hablamos: solo la regla. Si nombrara a Eevee,
# la pregunta "sola" ya traería el referente y no habría nada que comparar.
sistema = SystemMessage(content=(
    "Responde en español. Si no está claro de qué Pokémon se habla, pide que lo "
    "identifiquen antes de responder."
))
historial = [
    HumanMessage(content="Hablemos de Eevee."),
    AIMessage(content="Claro. Eevee tiene varias ramas: " + ", ".join(ramas) + "."),
]
seguimiento = HumanMessage(content="¿Y cuándo evoluciona?")
modelo = chat()

print("Pregunta sola:", modelo.invoke([sistema, seguimiento]).content)
print("Con historial:", modelo.invoke([sistema, *historial, seguimiento]).content)
```

## Qué deberías ver

Sin clave, las dos respuestas vienen del modo demo y lo dicen:

```text
[modo demo] no hay clave de ningún proveedor: las respuestas y los vectores son simulados y no se llama a ningún servicio. Los datos de PokéAPI sí son reales.
Pregunta sola: (demo) Necesito saber de qué Pokémon hablamos antes de responder.
Con historial: (demo) Con el historial sé que hablamos de Eevee: sus ramas dependen de piedras y del afecto.
```

Con un modelo real la forma es la misma: la primera respuesta pregunta de qué especie hablan; la segunda contesta por Eevee y puede nombrar las ramas. El texto cambia, la estructura no.

El dato que decide no es el system prompt ni la temperatura: es que en la segunda llamada viajan tres mensajes en vez de uno.

## Por qué el modelo «no recuerda»

Un modelo de lenguaje no guarda estado entre llamadas. Cuando decimos que «recuerda», en realidad le estamos volviendo a enviar la conversación completa cada vez. Por eso el costo crece con el largo del hilo: pagas otra vez por todo lo anterior.

Eso explica también por qué el capítulo siguiente existe. Si recordar es reenviar, en algún momento hay que decidir qué se reenvía y qué se corta.

**Pruébalo tú.** Quita el `AIMessage` del historial y deja solo el `HumanMessage`. ¿Sigue sabiendo de qué Pokémon hablan? Después cambia el seguimiento a «¿y sus habilidades?» y compara.

## Dónde se usa esto de verdad

En un asistente de atención, la diferencia entre «no sé de qué me hablas» y «te refiero al pedido que mencionaste» es exactamente esta lista. No es un truco de LangChain: es la forma en que funcionan todos los modelos por API.

Referencias: [PokéAPI](https://pokeapi.co/docs/v2) · [Memoria de corto plazo](https://docs.langchain.com/oss/python/langchain/short-term-memory)

[← 17. Un episodio Pokémon escrito en dos pasos](17-laboratorio-secuencial.md) · [Índice](index.md) · [19. Probé cuatro formas de recordarle a la Pokédex lo que hablamos](19-comparar-memorias.md) →
