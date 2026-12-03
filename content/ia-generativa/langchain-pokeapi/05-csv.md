---
title: "Una tabla de Pokémon que el chatbot pueda leer"
description: "Un archivo por Pokémon no escala. El CSV pone una fila por ficha, y el cargador la convierte en un documento con su URL de origen como metadato."
tags:
  - langchain
  - pokeapi
---

[LangChain con PokéAPI](index.md) · Capítulo 5 de 23

Seis fichas, seis archivos. Con mil Pokémon serían mil. Y comparar dos obliga a abrir dos archivos y cruzarlos a mano.

El CSV arregla las dos cosas: un archivo, una fila por Pokémon. También trae una ventaja que no se ve a simple vista: el grano. Cada fila es exactamente una ficha, así que el fragmento que recupere el buscador más adelante va a hablar de un Pokémon, no de media tabla.

Python y acceso a PokéAPI. [00. Preparar el laboratorio](00-preparar-laboratorio.md) · [Ver notebook en GitHub](https://github.com/JorgeMendezFredes/pokedex-tutorial-langchain/blob/main/aprendizaje/laboratorio/05-csv.ipynb)

## Escribir una fila por Pokémon

`NAMES` es la muestra fija del laboratorio: seis especies. `DictWriter` escribe la cabecera una vez y después una fila por Pokémon, tomando los valores por nombre de columna.

Los tipos se aplanan con `", ".join(...)` porque una celda de CSV es texto. Una lista de Python metida en una celda se vuelve difícil de leer y de parsear. `newline=""` es la recomendación de la documentación de `csv`: sin eso, algunas plataformas agregan un salto extra entre filas.

```python
import csv
from pokedex_langchain.laboratorio import ROOT, NAMES, ficha

ruta = ROOT / "datos" / "pokemon.csv"
ruta.parent.mkdir(exist_ok=True)
with ruta.open("w", encoding="utf-8", newline="") as archivo:
    writer = csv.DictWriter(archivo, fieldnames=["nombre", "tipos", "fuente"])
    writer.writeheader()
    for nombre in NAMES:
        datos = ficha(nombre)
        writer.writerow({"nombre": nombre, "tipos": ", ".join(datos["tipos"]),
                         "fuente": datos["fuente"]})
```

## Cargar las filas como documentos

`CSVLoader` hace una sola cosa: una fila, un `Document`. El contenido queda como líneas `columna: valor` y los metadatos guardan el número de fila. `source_column="fuente"` copia la URL a `metadata["source"]`, que es el campo que usan los lectores de LangChain para citar.

```python
from langchain_community.document_loaders import CSVLoader

docs = CSVLoader(str(ruta), source_column="fuente", encoding="utf-8").load()
print(len(docs))
print(docs[0].page_content, docs[0].metadata)
```

## Qué deberías ver

```text
6
nombre: pikachu
tipos: electric
fuente: https://pokeapi.co/api/v2/pokemon/pikachu/ {'source': 'https://pokeapi.co/api/v2/pokemon/pikachu/', 'row': 0}
```

Seis documentos, uno por Pokémon de la muestra. Las tres líneas siguientes son el contenido del primero, armado con el formato `columna: valor`. Al final, pegado, vienen los metadatos: el `print` recibió dos argumentos.

Fíjate en un detalle que parece un error y no lo es: la URL sale dos veces, en el texto y en los metadatos. El cargador deja la columna dentro del contenido y además la copia como fuente. Cuando cites una respuesta, usa `metadata["source"]` y deja el texto limpio.

También va a aparecer un `DeprecationWarning` sobre `langchain-community`. El paquete está en retirada y el cargador sigue funcionando igual; conviene saber por qué sale el aviso para no perseguir un problema que no existe.

## Por qué importa el grano

Un documento por fila significa que la búsqueda del capítulo 13 devuelve una ficha concreta. Si hubieras cargado el JSON completo como un solo documento, cualquier consulta traería la Pokédex entera y el modelo tendría que encontrar el dato solo, con el riesgo de mezclar dos Pokémon.

**Pruébalo tú.** Agrega una columna `habilidades` al `fieldnames` y al diccionario de la fila. El documento crece una línea y el contenido sigue siendo legible. Esa es la ventaja del formato `columna: valor` mientras las columnas son pocas; con quince, el texto empieza a pesar más que el dato y conviene replantear qué va al documento y qué va al metadato.

Referencias: [PokéAPI](https://pokeapi.co/docs/v2) · [LangChain](https://docs.langchain.com/oss/python/)

[← 04. ¿De dónde saca sus datos la Pokédex?](04-ingesta.md) · [Índice](index.md) · [06. El mismo Pokémon en cuatro formatos →](06-formatos.md)
