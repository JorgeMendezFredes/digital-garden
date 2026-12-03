---
title: "De texto libre a una ficha Pokémon"
description: "Una frase sirve para leer. Una app necesita campos con nombre y tipo. Pydantic define el contrato y LangChain obliga al modelo a cumplirlo, sin parsear texto a mano."
tags:
  - langchain
  - pokeapi
---

[LangChain con PokéAPI](index.md) · Capítulo 3 de 23

En el chat, «Bulbasaur es de tipo planta y veneno» está perfecto. En la pantalla que dibuja una tarjeta, no sirve: hay que saber dónde termina el nombre, dónde empiezan los tipos y cuántos son. Un texto libre no dice nada de eso.

El capítulo anterior produjo una frase. Este produce un objeto.

Instalación base. La clave para el modelo de chat se configura en el `.env` de la raíz. La PokéAPI requiere conexión a internet. [00. Preparar el laboratorio](00-preparar-laboratorio.md) · [Ver notebook en GitHub](https://github.com/JorgeMendezFredes/pokedex-tutorial-langchain/blob/main/aprendizaje/laboratorio/03-salida-estructurada.ipynb)

## El contrato

Tres campos alcanzan para la tarjeta. `BaseModel` los declara y valida al construir: si falta uno, o si `tipos` llega como texto en vez de lista, el objeto no se crea.

Un contrato no vuelve honesto al modelo. Vuelve verificable su respuesta: el error aparece acá, en la frontera, y no tres pantallas después cuando la tarjeta sale vacía.

```python
from pydantic import BaseModel

class Tarjeta(BaseModel):
    nombre: str
    tipos: list[str]
    habilidades: list[str]
```

## Pedir la ficha con forma

`with_structured_output` cambia el modo de invocar. En lugar de pedir texto y esperar que venga bien, se le entrega el esquema al modelo y se recibe el objeto ya construido. `model_dump()` lo devuelve a diccionario, que es lo que necesitas para guardarlo o mandarlo por HTTP.

La comprobación final es la parte que importa: no confía en que el modelo copió bien. Compara conjuntos y responde una pregunta chica y concreta —¿son los mismos tipos?— que se puede contestar sin leer la respuesta entera.

```python
import json
from pokedex_langchain.laboratorio import chat, ficha

origen = ficha("pikachu")
tarjeta = chat().with_structured_output(Tarjeta).invoke(
    "Expón estos campos conservando los identificadores originales: "
    + json.dumps(origen)
)
print(tarjeta.model_dump())
print("Tipos coinciden:", set(tarjeta.tipos) == set(origen["tipos"]))
```

## Qué deberías ver

```text
[modo demo] no hay clave de ningún proveedor: las respuestas y los vectores son simulados y no se llama a ningún servicio. Los datos de PokéAPI sí son reales.
{'nombre': 'pikachu', 'tipos': ['electric'], 'habilidades': ['static', 'lightning-rod']}
Tipos coinciden: True
```

El diccionario tiene los tres campos y los valores de la API. `True` cierra el capítulo.

La línea `[modo demo]` es el aviso del laboratorio. Acá la salida simulada no empieza con `(demo)` como en los capítulos de texto, porque lo que se imprime es un objeto ya validado, no una frase.

Hay que ser claro con lo que ese `True` prueba en cada modo. Con un proveedor configurado, el modelo llena el esquema y la comparación es una prueba real de fidelidad: si hubiera cambiado `electric` por `eléctrico`, daría `False`. Sin clave, el laboratorio arma el objeto copiando el JSON que recibió, así que el `True` demuestra que el contrato y la cadena funcionan, no que el modelo copie bien. Para eso hace falta el modo real.

## Por qué no basta con pedir «responde en JSON»

Un prompt que pide JSON a veces devuelve JSON con texto alrededor, comillas simples o un campo que nadie pidió. El esquema elimina esa clase de fallo porque la validación ocurre después de generar y antes de que tu código toque el dato. Es la diferencia entre confiar en el formato de una respuesta y exigirlo.

**Pruébalo tú.** Agrega `fuente: str` a `Tarjeta` y comprueba que el valor coincide con `origen["fuente"]`. En modo demo va a coincidir, porque el dato venía en la entrada; si cambias `"pikachu"` por `"charmander"`, la ficha cambia y el objeto también. Lo que no cambia es el código de la comprobación, y esa es la idea.

Referencias: [PokéAPI](https://pokeapi.co/docs/v2) · [LangChain](https://docs.langchain.com/oss/python/)

[← 02. De una pregunta a una respuesta de la Pokédex](02-flujo-chatbot.md) · [Índice](index.md) · [04. ¿De dónde saca sus datos la Pokédex? →](04-ingesta.md)
