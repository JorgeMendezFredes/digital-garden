---
title: "¿De dónde saca sus datos la Pokédex?"
description: "Consultar PokéAPI en cada pregunta funciona hasta que la red falla o el dato cambia. Guardar la ficha como archivo fija la versión, evita llamadas repetidas y deja algo que puedes abrir."
tags:
  - langchain
  - pokeapi
---

[LangChain con PokéAPI](index.md) · Capítulo 4 de 23

Cada capítulo hasta ahora consultó PokéAPI en vivo. Para aprender está bien. Para una aplicación que responde la misma pregunta cien veces, no: depende de la red, de la latencia y de que el dato no haya cambiado entre una consulta y la siguiente.

Guardar la ficha convierte una consulta en un archivo. Resuelve tres cosas de una vez: deja de depender de la red, fija la versión de los datos que usaste y te permite abrir el archivo para revisar qué llegó.

Python y acceso a PokéAPI. [00. Preparar el laboratorio](00-preparar-laboratorio.md) · [Ver notebook en GitHub](https://github.com/JorgeMendezFredes/pokedex-tutorial-langchain/blob/main/aprendizaje/laboratorio/04-ingesta.ipynb)

## De la respuesta HTTP al archivo

`ROOT` apunta a la carpeta del laboratorio, no a la carpeta desde donde lanzaste Jupyter. Por eso `datos/pikachu.json` queda siempre junto a los notebooks y el mismo código funciona en cualquier equipo. `mkdir(exist_ok=True)` basta porque `datos` cuelga directo de `ROOT`: no hace falta crear la cadena completa de carpetas.

```python
import json
from pathlib import Path
from pokedex_langchain.laboratorio import ROOT, ficha

destino = ROOT / "datos" / "pikachu.json"
destino.parent.mkdir(exist_ok=True)
destino.write_text(json.dumps(ficha("pikachu"), indent=2), encoding="utf-8")
print(destino)
```

El `indent=2` no es cosmético: hace que el archivo se lea a ojo. Y como `tipos` se guarda como lista y no como texto, cualquier programa puede recorrerla sin adivinar dónde cortar.

## Leerla de vuelta

Este es el paso que casi nunca se muestra y el que decide si la ingesta sirvió. Si el archivo no se puede volver a cargar, no tienes datos: tienes un error guardado en disco.

```python
recuperada = json.loads(destino.read_text(encoding="utf-8"))
print(recuperada["nombre"], recuperada["fuente"])
```

## Qué deberías ver

```text
/tmp/nbfinal/lab/datos/pikachu.json
pikachu https://pokeapi.co/api/v2/pokemon/pikachu/
```

La ruta de la primera línea es la del laboratorio donde se ejecutó el notebook que produjo esta salida. En tu copia vas a ver la tuya, terminada en `datos/pikachu.json`: lo importante es que apunte adentro de `laboratorio/`.

La segunda línea confirma las dos cosas que buscábamos. El nombre, para saber que el archivo tiene lo que crees. Y la procedencia, que no es decoración: es el recibo. Si una respuesta sale rara, abres esa URL y comparas con el original.

## Lo que se pierde sin archivo

Sin copia local, cada pregunta vuelve a la API. Más lento, más frágil y sin forma de saber qué versión del dato respondió. También sin forma de auditar: si el modelo dijo «eléctrico» y la API dice `electric`, necesitas el original para distinguir una traducción de una invención.

En el capítulo 5 el mismo contenido pasa a una tabla y en el 6 a cuatro formatos distintos. Los tres capítulos responden a la misma pregunta: en qué forma quiero que el dato entre al sistema.

**Pruébalo tú.** Guarda también `charmander.json` cambiando el nombre en dos lugares. Después piensa dónde anotarías la fecha: `fuente` dice de dónde vino, pero no cuándo. Un campo `descargado` con `datetime.now(timezone.utc).isoformat()` —importando `datetime` y `timezone` de `datetime`— responde esa duda sin tocar el resto del archivo.

Referencias: [PokéAPI](https://pokeapi.co/docs/v2) · [LangChain](https://docs.langchain.com/oss/python/)

[← 03. De texto libre a una ficha Pokémon](03-salida-estructurada.md) · [Índice](index.md) · [05. Una tabla de Pokémon que el chatbot pueda leer →](05-csv.md)
