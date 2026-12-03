---
title: "Una Pokédex con un modelo que corre en tu computador"
description: "Cambiar de proveedor no cambia la cadena. En este capítulo pasamos de un modelo en la nube a uno local y miramos qué se mantiene y qué se rompe."
tags:
  - langchain
  - pokeapi
---

[LangChain con PokéAPI](index.md) · Capítulo 22 de 23

Todos los capítulos anteriores mandaron el texto a un servicio en la nube. Este hace la pregunta opuesta: **¿qué tendría que cambiar para que el modelo viva en mi equipo?**

La respuesta es la mejor noticia de toda la serie: casi nada. La cadena `prompt | modelo` no sabe ni le importa de dónde viene el texto. Eso es lo que hace útil a LangChain: el proveedor es una pieza intercambiable, no la arquitectura.

Instalación local opcional y conexión para los pesos. [00. Preparar el laboratorio](00-preparar-laboratorio.md) · [Ver notebook en GitHub](https://github.com/JorgeMendezFredes/pokedex-tutorial-langchain/blob/main/aprendizaje/laboratorio/22-falcon-local.ipynb)

## El patrón: un modelo es una función

Aquí está el capítulo entero en una idea. Un modelo local, visto desde la cadena, es **algo que recibe texto y devuelve texto**. `RunnableLambda` convierte cualquier función de Python en esa pieza.

```python
import importlib.util
import shutil

from langchain_core.prompts import PromptTemplate
from langchain_core.runnables import RunnableLambda

from pokedex_langchain.laboratorio import ficha, modelo_local_simulado

ram_gb = shutil.os.sysconf("SC_PAGE_SIZE") * shutil.os.sysconf("SC_PHYS_PAGES") / 1024**3
hay_transformers = importlib.util.find_spec("transformers") is not None
alcanza = hay_transformers and ram_gb >= 8

if alcanza:
    from transformers import pipeline

    generar = pipeline("text-generation", model="tiiuae/falcon-rw-1b", device=-1)
    print(f"Falcon real ({ram_gb:.1f} GB de RAM). La primera vez descarga los pesos.")
else:
    generar = modelo_local_simulado()
    motivo = "falta transformers" if not hay_transformers else f"hay {ram_gb:.1f} GB de RAM y se piden 8"
    print(f"Modelo local simulado: {motivo}.")

prompt = PromptTemplate.from_template(
    "Pokemon: Squirtle\nType: water\nPokemon: {nombre}\nType: {tipos}\n"
    "Question: What type is {nombre}?\nAnswer:"
)
local = RunnableLambda(lambda entrada: generar(
    entrada.to_string(), max_new_tokens=24, do_sample=False, return_full_text=False
)[0]["generated_text"])
datos = ficha("pikachu")
print((prompt | local).invoke({"nombre": datos["nombre"], "tipos": ", ".join(datos["tipos"])}))
```

Fíjate en lo que **no** cambió: el `prompt`, la forma de invocar y el diccionario de entrada son idénticos a los del capítulo 15. Solo cambió quién genera el texto.

## Qué deberías ver

Si tienes `transformers` y al menos 8 GB de RAM, verás texto generado por Falcon: corto, a veces incoherente, con el formato del ejemplo a medio copiar. Falcon RW 1B es un modelo **base**, no está afinado para conversar: continúa texto, no responde.

Si tu equipo no llega a 8 GB, el capítulo lo dice y usa un simulador con la misma entrada y salida. No vas a ver una respuesta inteligente: vas a ver la cadena funcionando, que es lo que este capítulo enseña.

**Pruébalo tú.** Cambia `ficha("pikachu")` por `ficha("charmander")` y observa si el modelo mantiene el formato cuando recibe un tipo distinto. Después cambia `max_new_tokens` y mira cuánto texto se corta.

## La pregunta que sí importa: ¿para qué correr local?

Un modelo local no es gratis: ocupa disco, consume RAM, calienta el equipo y responde más lento que la nube. A cambio te da tres cosas que la API no: **privacidad** (los datos no salen), **disponibilidad** (funciona sin internet) y **costo marginal cero** una vez descargado el modelo.

No conviene cuando necesitas calidad alta, contexto largo o velocidad. Un 1B de parámetros no compite con un modelo grande. La decisión honesta es: prueba local para volúmenes altos y datos sensibles; usa la nube para lo que requiere criterio.

Referencias: [PokéAPI](https://pokeapi.co/docs/v2) · [LangChain](https://docs.langchain.com/oss/python/) · [Falcon RW 1B](https://huggingface.co/tiiuae/falcon-rw-1b)

[← 21. La misión del agente de la Pokédex](21-agente.md) · [Índice](index.md) · [23. Cerrar el círculo con la pregunta de Eevee](23-reto-final.md) →
