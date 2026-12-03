---
title: "Del JSON de PokéAPI a una búsqueda semántica"
description: "Cargar, dividir, vectorizar e indexar: el circuito completo con dos formatos. La búsqueda devuelve una ficha legible y, al lado, un fragmento de JSON inservible."
tags:
  - langchain
  - pokeapi
---

[LangChain con PokéAPI](index.md) · Capítulo 12 de 23

Hasta acá cada pieza funcionó por separado: sabes descargar una ficha, cortarla, vectorizarla y buscar. Este capítulo las enchufa en orden, y lo hace con dos archivos de formatos distintos, porque así llegan los datos en un proyecto real: un CSV por aquí, un PDF por allá, un JSON de una API.

El paso que une todo se llama **ingesta**. Es aburrido y es donde se decide la calidad de todo lo que viene después: si el texto entra mal, la búsqueda devuelve basura finamente indexada.

Instalación base. Para usar embeddings de un proveedor, configura su clave en el `.env` de la raíz. Sin clave, los vectores son simulados y el aviso lo dice. La PokéAPI requiere conexión a internet. [00. Preparar el laboratorio](00-preparar-laboratorio.md) · [Ver notebook en GitHub](https://github.com/JorgeMendezFredes/pokedex-tutorial-langchain/blob/main/aprendizaje/laboratorio/12-ingesta-semantica.ipynb)

## Generar dos documentos

Guardamos la ficha de Bulbasaur como texto y una línea de Squirtle como PDF. Son dos fuentes que no se parecen en nada, y ese es el punto: el loader se encarga de que ambas salgan como `Document`.

```python
import json
from reportlab.pdfgen import canvas
from pokedex_langchain.laboratorio import ROOT, ficha

carpeta = ROOT / "datos" / "ingesta"
carpeta.mkdir(parents=True, exist_ok=True)
archivo_txt = carpeta / "bulbasaur.txt"
archivo_pdf = carpeta / "squirtle.pdf"
bulba, squirtle = ficha("bulbasaur"), ficha("squirtle")
archivo_txt.write_text(json.dumps(bulba, indent=2), encoding="utf-8")
pdf = canvas.Canvas(str(archivo_pdf))
pdf.drawString(60, 760, "Squirtle. Tipos: " + ", ".join(squirtle["tipos"]))
pdf.save()
```

## Cargar, dividir e indexar

El loader devuelve `Document` con `metadata["source"]` apuntando al archivo local. Como esa ruta solo existe en tu equipo, la reemplazamos por la URL de PokéAPI: así la cita final apunta a la fuente real.

```python
from langchain_community.document_loaders import PyPDFLoader, TextLoader
from langchain_text_splitters import RecursiveCharacterTextSplitter
from pokedex_langchain.laboratorio import almacen

grupo_txt = TextLoader(str(archivo_txt), encoding="utf-8").load()
grupo_pdf = PyPDFLoader(str(archivo_pdf)).load()
for grupo, fuente in ((grupo_txt, bulba["fuente"]), (grupo_pdf, squirtle["fuente"])):
    for doc in grupo:
        doc.metadata["source"] = fuente
bloques = RecursiveCharacterTextSplitter(chunk_size=150, chunk_overlap=25)
store = almacen(bloques.split_documents(grupo_txt + grupo_pdf))
for doc in store.similarity_search("Pokémon de agua Squirtle", k=2):
    print(doc.page_content, doc.metadata["source"])
```

`almacen()` sin argumentos indexa las seis fichas del laboratorio; con una lista, indexa lo que le pases. Acá le pasamos solo los dos documentos recién cargados.

## Qué deberías ver

Antes de los resultados salen dos avisos: `langchain-community` está en desuso y los loaders se están moviendo a paquetes propios, y el banner de modo demo. Ninguno rompe nada en este capítulo:

```text
[modo demo] no hay clave de ningún proveedor: las respuestas y los vectores son simulados y no se llama a ningún servicio. Los datos de PokéAPI sí son reales.
Squirtle. Tipos: water https://pokeapi.co/api/v2/pokemon/squirtle/
"chlorophyll"
  ],
  "fuente": "https://pokeapi.co/api/v2/pokemon/bulbasaur/"
} https://pokeapi.co/api/v2/pokemon/bulbasaur/
```

El primer resultado responde la consulta: el PDF dice «Squirtle. Tipos: water». El segundo es la advertencia del capítulo 8 cobrada en vivo: es un pedazo del JSON de Bulbasaur, cortado con `chunk_size=150`, que empieza en `"chlorophyll"` y **no trae nombre ni tipos**: lo único que lo identifica es la URL del final. El buscador lo devolvió porque `almacen` siempre entrega k documentos; no porque sirva.

El problema no es el divisor: es que guardamos el JSON con `indent=2`, en varias líneas, y el divisor recursivo cortó por saltos de línea. Si en vez de eso escribes el JSON compacto en una sola línea, o conviertes la ficha a una frase legible —como hace `documentos()` en los capítulos anteriores—, cada fragmento se explica solo.

## Por qué esto importa

En producción la pregunta no es «¿funciona el ejemplo?», sino «¿qué pasa cuando llega el PDF número 400 con tablas?». La ingesta es el único paso donde puedes revisar el texto antes de que se convierta en vectores. Una vez indexado, un fragmento malo se sigue recuperando para siempre.

**Pruébalo tú.** Borra el `indent=2` del `write_text` y vuelve a ejecutar. Compara los dos resultados: ¿alguna vez aparece un fragmento que no incluya el nombre del Pokémon? Ese es el criterio con el que se juzga una ingesta, antes de mirar puntajes.

Referencias: [PokéAPI](https://pokeapi.co/docs/v2) · [Document loaders](https://docs.langchain.com/oss/python/integrations/document_loaders) · [Text splitters](https://docs.langchain.com/oss/python/integrations/splitters)

[← 11. La biblioteca Pokémon que busca por similitud](11-almacen-vectorial.md) · [Índice](index.md) · [13. El bibliotecario que trae justo las fichas que necesitas →](13-retriever.md)
