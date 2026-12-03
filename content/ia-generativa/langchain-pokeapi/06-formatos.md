---
title: "El mismo Pokémon en cuatro formatos"
description: "La ficha de Squirtle en JSON, Markdown, HTML y PDF. Mismo contenido, cuatro niveles de estructura perdida: lo que llega al modelo depende del envase."
tags:
  - langchain
  - pokeapi
---

[LangChain con PokéAPI](index.md) · Capítulo 6 de 23

La misma frase —«squirtle: water»— guardada en cuatro archivos. Al abrirlos, no devuelven lo mismo: uno entrega campos, otro entrega marcas, otro entrega solo caracteres.

Esa diferencia decide cuánto puede entender el modelo. Por eso el capítulo fabrica las cuatro versiones desde la misma ficha: mismo contenido, distinto envase, para que la comparación sea justa.

Python y acceso a PokéAPI. [00. Preparar el laboratorio](00-preparar-laboratorio.md) · [Ver notebook en GitHub](https://github.com/JorgeMendezFredes/pokedex-tutorial-langchain/blob/main/aprendizaje/laboratorio/06-formatos.ipynb)

## Cuatro envases

El JSON se escribe con `json.dumps`, sin indentación, porque acá importa el contenido y no la lectura a ojo. El Markdown lleva un encabezado. El HTML usa `escape` para que un `&` o un `<` no rompan el marcado. El PDF se dibuja con ReportLab en texto seleccionable: así se compara la extracción sin sumar el problema del OCR.

```python
import json
from html import escape
from reportlab.pdfgen import canvas
from pokedex_langchain.laboratorio import ROOT, ficha

carpeta = ROOT / "datos" / "formatos"
carpeta.mkdir(parents=True, exist_ok=True)
datos = ficha("squirtle")
texto = f'{datos["nombre"]}: {", ".join(datos["tipos"])}'
(carpeta / "ficha.json").write_text(json.dumps(datos), encoding="utf-8")
(carpeta / "ficha.md").write_text(f"# Ficha\n\n{texto}", encoding="utf-8")
(carpeta / "ficha.html").write_text(f"<p>{escape(texto)}</p>", encoding="utf-8")
pdf = canvas.Canvas(str(carpeta / "ficha.pdf"))
pdf.drawString(60, 760, texto)
pdf.save()
```

## Leer según la extensión

El bucle ordena los archivos antes de recorrerlos, así que la salida va por extensión y no en el orden en que los escribiste. Para cada uno elige la herramienta: `json.loads` interpreta, `PyPDFLoader` extrae, `TextLoader` conserva.

```python
from langchain_community.document_loaders import PyPDFLoader, TextLoader

for ruta in sorted(carpeta.glob("ficha.*")):
    if ruta.suffix == ".json":
        contenido = json.loads(ruta.read_text(encoding="utf-8"))
    elif ruta.suffix == ".pdf":
        contenido = PyPDFLoader(str(ruta)).load()[0].page_content
    else:
        contenido = TextLoader(str(ruta), encoding="utf-8").load()[0].page_content
    print(ruta.suffix, contenido)
```

El patrón `ficha.*` deja fuera cualquier otro archivo de la carpeta. Sin ese filtro, el bucle se tropieza con lo primero que encuentre.

## Qué deberías ver

```text
.html <p>squirtle: water</p>
.json {'nombre': 'squirtle', 'tipos': ['water'], 'habilidades': ['torrent', 'rain-dish'], 'fuente': 'https://pokeapi.co/api/v2/pokemon/squirtle/'}
.md # Ficha

squirtle: water
.pdf squirtle: water
```

Cuatro lecturas del mismo hecho. El JSON devuelve un diccionario con cuatro campos: la estructura sobrevive completa. El HTML devuelve el párrafo con sus etiquetas: está el texto y está la marca. El Markdown conserva el `#`, o sea que el título sigue siendo título. El PDF devuelve la frase pelada: sin campos, sin marcas, sin jerarquía.

El PDF no es inútil por eso. Es el único de los cuatro donde la estructura se perdió, y si el original hubiera tenido dos columnas o una tabla, esa estructura tampoco aparecería. Para una ficha de tres campos da lo mismo; para un informe de cuentas, no.

## Cuál usar

JSON cuando el dato va a seguir siendo dato. Markdown cuando lo lee una persona o un modelo y quieres conservar algo de jerarquía. HTML cuando ya viene de la web. PDF cuando es lo único que hay. La regla práctica: elige el formato que conserve la estructura que necesitas y no agregues una capa más de la que vas a usar.

**Pruébalo tú.** Cambia el patrón a `"*.pdf"`, agrega una segunda página al PDF y cuenta lo que devuelve el cargador. `PyPDFLoader` entrega un documento por página, cada uno con `metadata["page"]` numerado desde cero. Ese detalle es el que permite citar «página 2» cuando la respuesta sale de un documento largo.

Referencias: [PokéAPI](https://pokeapi.co/docs/v2) · [LangChain](https://docs.langchain.com/oss/python/)

[← 05. Una tabla de Pokémon que el chatbot pueda leer](05-csv.md) · [Índice](index.md) · [07. Cómo partir una ficha Pokémon en fragmentos útiles →](07-divisor-caracteres.md)
