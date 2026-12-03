---
title: "Cómo partir una ficha Pokémon en fragmentos útiles"
description: "Antes de buscar por parecido hay que decidir qué es una unidad de texto. Cortar cada N caracteres rompe las fichas; cortar por línea las deja enteras."
tags:
  - langchain
  - pokeapi
---

[LangChain con PokéAPI](index.md) · Capítulo 7 de 23

Un modelo no puede recibir «toda la Pokédex»: hay un límite de texto, y además pagar por tokens que no se usan es tirar plata. Así que hay que **partir** el contenido en trozos.

Ese corte parece un detalle técnico y no lo es. Si partes mal, el fragmento que recuperes después va a estar incompleto, y la respuesta saldrá mal aunque el modelo sea bueno. Este capítulo es sobre dónde cortar.

Instalación base. [00. Preparar el laboratorio](00-preparar-laboratorio.md) · [Ver notebook en GitHub](https://github.com/JorgeMendezFredes/pokedex-tutorial-langchain/blob/main/aprendizaje/laboratorio/07-divisor-caracteres.ipynb)

## La pregunta antes del código

Si tuvieras que mandarle a alguien *una* parte de esta ficha:

> **Pikachu.** Ratón amarillo que almacena y descarga electricidad. Tipo: electric. Habilidades: static, lightning-rod.

¿Cortarías por la mitad de la palabra «electricidad»? Obviamente no. Cortar cada N caracteres hace exactamente eso, porque no sabe qué es una palabra ni qué es una ficha.

`CharacterTextSplitter` tiene dos formas de trabajar: con un separador (corta por ahí y respeta las unidades) o sin separador (corta donde caiga).

```python
from langchain_text_splitters import CharacterTextSplitter
from pokedex_langchain.laboratorio import documentos

lineas = [doc.page_content for doc in documentos()]
texto = "\n".join(lineas)
print(f"Texto completo: {len(texto)} caracteres en {len(lineas)} líneas\n")


def cortadas(fragmentos):
    """Fichas que no quedaron completas dentro de ningún fragmento."""
    return sum(1 for linea in lineas if not any(linea in fragmento for fragmento in fragmentos))


print("Corte a ciegas, cada 80 caracteres:")
ciego = CharacterTextSplitter(separator="", chunk_size=80, chunk_overlap=0).split_text(texto)
print(f"  {len(ciego)} fragmentos, {cortadas(ciego)} fichas partidas")
for fragmento in ciego[:3]:
    print(f"  · {fragmento[:70]}…")
print()

print("Corte por línea, un fragmento por ficha:")
por_linea = CharacterTextSplitter(separator="\n", chunk_size=210, chunk_overlap=0).split_text(texto)
print(f"  {len(por_linea)} fragmentos, {cortadas(por_linea)} fichas partidas")
for fragmento in por_linea[:3]:
    print(f"  · {fragmento[:70]}…")
```

## Qué deberías ver

El texto completo son **903 caracteres en 6 líneas**, una por Pokémon. El resultado del experimento:

```text
Corte a ciegas, cada 80 caracteres:
  12 fragmentos, 6 fichas partidas
  · Ratón amarillo que almacena y descarga electricidad. Datos de la ficha…
  · ": "pikachu", "tipos": ["electric"], "habilidades": ["static", "lightn…

Corte por línea, un fragmento por ficha:
  6 fragmentos, 0 fichas partidas
  · Ratón amarillo que almacena y descarga electricidad. Datos de la ficha…
  · Roedor eléctrico, evolución de Pikachu. Datos de la ficha: {"nombre": …
```

Dos números dicen todo: **6 de 6 fichas partidas** en el primer caso, **0 de 6** en el segundo. El fragmento que empieza con `": "pikachu"` no tiene nombre ni contexto: si el buscador lo devuelve, el modelo no sabe de qué Pokémon habla.

## Por qué esto importa para lo que viene

En el capítulo 9 vas a buscar por parecido. La calidad de esa búsqueda depende de que cada fragmento se explique solo. Un fragmento con medio JSON no se explica.

La regla práctica: **un fragmento debe contener una idea completa**. Si al leerlo no sabes de qué habla, está mal cortado.

**Pruébalo tú.** Cambia `chunk_size` a 40 y 300 en el corte por línea. Verás que LangChain avisa «Created a chunk of size …, which is longer than the specified…» y no parte la línea: cuando el separador no deja cumplir el tamaño, prefiere respetar la unidad antes que el número.

## Cuándo no haría falta

Si cada ficha cabe completa en el contexto y el catálogo es pequeño, no necesitas partir nada. Partir es una necesidad de escala: aparece cuando hay más texto del que puedes enviar.

Referencias: [PokéAPI](https://pokeapi.co/docs/v2) · [Text splitters](https://docs.langchain.com/oss/python/langchain/splitters)

[← 06. El mismo Pokémon en cuatro formatos](06-formatos.md) · [Índice](index.md) · [08. Cómo evitar que una evolución quede cortada a la mitad](08-divisor-recursivo.md) →
