---
title: "¿Y si mi Pokédex pudiera conversar?"
description: "Eevee no tiene una evolución, tiene ocho. La serie parte por el árbol que entrega PokéAPI: sin datos que se puedan abrir, un chatbot solo produce frases plausibles."
tags:
  - langchain
  - pokeapi
---

[LangChain con PokéAPI](index.md) · Capítulo 1 de 23

Le preguntas a un chatbot de Pokémon cuál es la evolución nocturna de Eevee. Responde «Umbreon», sin dudar. Le preguntas por una especie que salió el mes pasado y también responde sin dudar. Esa seguridad pareja es el problema: el modelo no distingue entre lo que sabe y lo que está inventando.

Esta serie construye una Pokédex que conversa en español con una regla: cada dato sale de PokéAPI y se puede contrastar. Y parte por el caso que rompe la idea de la respuesta única: Eevee no evoluciona a una forma, evoluciona a ocho.

Python y acceso a PokéAPI. [00. Preparar el laboratorio](00-preparar-laboratorio.md) · [Ver notebook en GitHub](https://github.com/JorgeMendezFredes/pokedex-tutorial-langchain/blob/main/aprendizaje/laboratorio/01-reto-eevee.ipynb)

## Ocho ramas, no una

La API tampoco guarda las evoluciones dentro del Pokémon. El endpoint del Pokémon enlaza a su especie, y la especie enlaza a una cadena evolutiva con forma de árbol. Por eso el laboratorio hace dos consultas antes de imprimir algo: una a la especie y otra a la cadena.

```python
from pokedex_langchain.laboratorio import evolucion

arbol = evolucion("eevee")
directas = [rama["destino"] for rama in arbol["ramas"] if rama["origen"] == "eevee"]
print(", ".join(sorted(directas)))
print(arbol["fuente"])
```

## Qué deberías ver

```text
espeon, flareon, glaceon, jolteon, leafeon, sylveon, umbreon, vaporeon
https://pokeapi.co/api/v2/evolution-chain/67/
```

Ocho nombres y una URL. El orden alfabético lo pone `sorted`, no la API: el árbol no viene ordenado así. Las condiciones de cada rama —nivel, piedra, afecto— están en los mismos datos, aunque este primer capítulo no las use.

Ninguno de los ocho es Eevee, y eso confunde la primera vez. La lista guarda destinos; el Pokémon del que preguntaste es el origen del árbol, no una rama.

La URL es la parte que hace útil al capítulo. Ábrela y vas a ver el mismo árbol que imprimió el código. Eso es lo que significa «contrastable»: no hay que creerle al programa.

## Por qué partir por acá

Un modelo podría contestar la pregunta de Eevee sin consultar nada. También podría contestarla mal, y la respuesta tendría exactamente la misma forma que la correcta. Todo lo que viene después —prompts, divisores, vectores, memoria, agentes— existe para que el texto que lee el modelo salga de un lugar que puedes abrir. Sin ese paso, la Pokédex es una máquina de frases plausibles.

El capítulo 2 toma una ficha cualquiera y la convierte en respuesta. Antes conviene mirar el árbol completo: la pregunta que abre la serie tiene una condición, y es que la Pokédex sepa consultar antes de hablar.

**Pruébalo tú.** Cambia `"eevee"` por `"bulbasaur"` y predice qué nombre va a faltar en la lista antes de correr la celda. La lista solo tiene destinos, así que el Pokémon del que preguntas no aparece aunque sea el protagonista de la cadena.

Referencias: [PokéAPI](https://pokeapi.co/docs/v2) · [LangChain](https://docs.langchain.com/oss/python/)

[Índice](index.md) · [02. De una pregunta a una respuesta de la Pokédex →](02-flujo-chatbot.md)
