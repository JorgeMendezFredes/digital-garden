---
title: "Cerrar el círculo con la pregunta de Eevee"
description: "El agente consulta la cadena evolutiva y la respuesta se contrasta con la fuente del capítulo 1. En modo demo no redacta: copia el JSON. El formato y las condiciones por rama quedan como ejercicio."
tags:
  - langchain
  - pokeapi
---

[LangChain con PokéAPI](index.md) · Capítulo 23 de 23

El primer capítulo terminó con ocho nombres y una URL: `https://pokeapi.co/api/v2/evolution-chain/67/`. La idea era que no hubiera que creerle al programa. Cualquiera abre esa dirección y ve el mismo árbol.

Veintidós capítulos después, la pregunta vuelve. Ahora la hace un agente que decide consultar, y la respuesta se compara con la misma fuente. Si el dato no coincide, algo se rompió en el camino.

Conviene decirlo claro: este cuaderno no repasa todo lo que hizo la serie. Hace una sola cosa, y la hace completa: repite la pregunta inicial por el camino nuevo y la contrasta con la PokéAPI.

Instalación base y una clave de un proveedor (OpenAI, DeepSeek u OpenRouter); sin clave, el cuaderno corre en modo demo. La PokéAPI requiere conexión a internet. [00. Preparar el laboratorio](00-preparar-laboratorio.md) · [Ver notebook en GitHub](https://github.com/JorgeMendezFredes/pokedex-tutorial-langchain/blob/main/aprendizaje/laboratorio/23-reto-final.ipynb)

## Preguntar y contrastar

```python
from langchain.agents import create_agent
from pokedex_langchain.laboratorio import chat, evolucion, herramientas

agente = create_agent(
    model=chat(), tools=herramientas(),
    system_prompt=("Responde en español. Para evoluciones, consulta la herramienta. "
                   "Distingue las ramas directas y cita la URL. Si hay condiciones ambiguas, dilo."),
)
pregunta = "¿Cuáles son las evoluciones directas de Eevee? Dame solo nombres y la fuente."
salida = agente.invoke({"messages": [{"role": "user", "content": pregunta}]},
                       config={"recursion_limit": 15})
print(salida["messages"][-1].content)

datos = evolucion("eevee")
esperadas = sorted(r["destino"] for r in datos["ramas"] if r["origen"] == "eevee")
print("Referencia para comparar:", ", ".join(esperadas), datos["fuente"])
```

## Qué deberías ver

```text
[modo demo] no hay clave de ningún proveedor: las respuestas y los vectores son simulados y no se llama a ningún servicio. Los datos de PokéAPI sí son reales.
(demo) Con lo que devolvió la herramienta: {"raiz": "eevee", "ramas": [{"origen": "eevee", "destino": "vaporeon", "condiciones": [{"version_group": {"name": "red-blue", "url": "https://pokeapi.co/api/v2/version-group/1/"}, "is_default": true, "item": {"name": "water-stone", "url": "https://pokeapi.co/api/v2/item/84/"}, "trigger": {"name": "use-item", "url": "https://pokeapi.co/api/v2/evolution-trigger/3/"}, "gender": null, "held_item": nul
Referencia para comparar: espeon, flareon, glaceon, jolteon, leafeon, sylveon, umbreon, vaporeon https://pokeapi.co/api/v2/evolution-chain/67/
```

La primera línea termina a mitad de palabra, y no es un error: en demo el modelo no redacta, copia los primeros 400 caracteres de lo que devolvió la herramienta. El corte es del demo, no de la API.

La segunda línea es la que vale. Ocho nombres en orden alfabético y la URL de la cadena. Son exactamente los mismos ocho y la misma URL que imprimió el capítulo 1. El círculo se cerró: lo que el agente consultó salió del mismo lugar que puedes abrir en el navegador.

Mira también qué herramienta eligió. El JSON que aparece es la cadena evolutiva, no una ficha: el agente pidió `consultar_evoluciones`, no `consultar_ficha`, sin que nadie se lo indicara paso a paso. La instrucción de sistema y la descripción de la herramienta bastaron.

Con clave, esa primera línea sería una frase: los ocho nombres, la URL y, si el modelo hace caso, la advertencia de que las condiciones dependen del juego. Lo que no cambia es la referencia: la comparación se hace igual, porque el contraste no depende del modelo.

## Lo que el demo no prueba

En demo se comprueba la cañería: la pregunta, la llamada, el dato y la fuente. No se comprueba la redacción. Un texto mal formateado y uno correcto no se distinguen cuando el modelo solo copia el JSON.

Y hay algo que el cuaderno deja fuera a propósito: las condiciones. La respuesta pide solo nombres, porque explicar «con piedra de agua» o «de día con afecto alto» exige leer cada rama, y una misma rama puede repetirse por versión del juego.

**Pruébalo tú.** Pide las condiciones de una sola rama —«¿Cómo evoluciona Eevee a Vaporeon?»— y compara con `datos["ramas"][0]["condiciones"]`. Cuenta cuántas entradas trae y cuántos `version_group` distintos aparecen. Después pide las ocho y mira si el agente agrupa o repite. Ese es el paso que el cuaderno no da.

## Con qué te quedas

La serie empezó con un modelo que contestaba «Umbreon» sin dudar y sin fuente. Termina con un agente que consulta, cita y se puede contradecir con una URL. El modelo no se volvió más confiable en el camino. Lo que cambió fue lo que tiene delante: fragmentos completos, vectores, memoria y herramientas que devuelven datos que existen.

Esa es toda la idea. Si un dato no se puede abrir, no es un dato: es una frase bien escrita.

Referencias: [PokéAPI](https://pokeapi.co/docs/v2) · [LangChain](https://docs.langchain.com/oss/python/)

[← 22. Una Pokédex con un modelo que corre en tu computador](22-falcon-local.md) · [Índice](index.md)
