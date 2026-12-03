---
title: "Cómo evitar que una evolución quede cortada a la mitad"
description: "El divisor recursivo prueba separadores de mayor a menor. Sobre texto legible respeta las ramas; sobre JSON crudo despedaza el objeto, y ahí se ve por qué importa cómo se guardan los datos."
tags:
  - langchain
  - pokeapi
---

[LangChain con PokéAPI](index.md) · Capítulo 8 de 23

En el capítulo anterior cortamos por líneas y funcionó. Pero una línea puede ser más larga que el límite, y ahí el corte por carácter simple no tiene de dónde agarrarse. La solución se llama **divisor recursivo** y su idea es de sentido común: intenta cortar por el separador más grande; si no alcanza, prueba uno más chico; y así hasta el carácter.

Piensa en cómo cortarías una carta. Primero por párrafos. Si un párrafo es muy largo, por oraciones. Si una oración no cabe, por palabras. Nunca por letras, salvo que no quede otra. Eso es exactamente lo que hace `RecursiveCharacterTextSplitter`.

Instalación base. [00. Preparar el laboratorio](00-preparar-laboratorio.md) · [Ver notebook en GitHub](https://github.com/JorgeMendezFredes/pokedex-tutorial-langchain/blob/main/aprendizaje/laboratorio/08-divisor-recursivo.ipynb)

## Primero, texto legible

El experimento tiene una trampa que vale la pena ver. Vamos a pasarle la cadena de Eevee de dos formas: como frases legibles y como el JSON crudo de la API.

```python
import json

from langchain_text_splitters import RecursiveCharacterTextSplitter
from pokedex_langchain.laboratorio import evolucion

# Texto legible: una rama por línea, con su condición.
ramas = evolucion("eevee")["ramas"]
lineas = []
for rama in ramas:
    detalle = rama["condiciones"][0] if rama["condiciones"] else {}
    piedra = (detalle.get("item") or {}).get("name") or detalle.get("trigger", {}).get("name", "?")
    lineas.append(f"{rama['origen']} evoluciona a {rama['destino']} con {piedra}")
texto = "\n".join(lineas)
print(f"{len(ramas)} ramas, {len(texto)} caracteres\n")


def partidas(fragmentos):
    """Ramas que no aparecen completas en ningún fragmento."""
    return sum(1 for linea in lineas if not any(linea in bloque for bloque in fragmentos))


for solapamiento in (0, 25):
    divisor = RecursiveCharacterTextSplitter(
        separators=["\n", ", ", " ", ""], chunk_size=60, chunk_overlap=solapamiento
    )
    bloques = divisor.split_text(texto)
    print(f"solapamiento {solapamiento:2}: {len(bloques):3} fragmentos, "
          f"{partidas(bloques)} ramas cortadas, "
          f"{sum(len(b) for b in bloques)} caracteres en total")
    for bloque in bloques[:2]:
        print("   · " + bloque.replace("\n", " / ")[:100])
    print()

# El mismo contenido como JSON crudo: el divisor no sabe qué es un objeto.
crudo = "\n".join(json.dumps(rama, ensure_ascii=False) for rama in ramas)
bloques_crudos = RecursiveCharacterTextSplitter(chunk_size=120, chunk_overlap=0).split_text(crudo)
print(f"JSON crudo: {len(bloques_crudos)} fragmentos de un objeto que ya no se puede leer.")
for bloque in bloques_crudos[:2]:
    print("   · " + bloque[:100])
```

## Qué deberías ver

```text
8 ramas, 329 caracteres

solapamiento  0:   8 fragmentos, 0 ramas cortadas, 322 caracteres en total
   · eevee evoluciona a vaporeon con water-stone
   · eevee evoluciona a jolteon con thunder-stone

solapamiento 25:   8 fragmentos, 0 ramas cortadas, 322 caracteres en total

JSON crudo: 216 fragmentos de un objeto que ya no se puede leer.
   · {"origen": "eevee", "destino": "vaporeon", "condiciones": [{"version_group": {"name": "red-blue", "u
   · "https://pokeapi.co/api/v2/version-group/1/"}, "is_default": true, "item": {"name": "water-stone", "
```

Tres cosas que mirar:

1. **0 ramas cortadas** con texto legible. El divisor bajó de párrafo a línea y respetó cada frase completa.
2. **El solapamiento no cambió nada** (8 fragmentos en ambos casos). El solapamiento repite texto entre fragmentos vecinos para que una idea no quede partida entre dos; cuando cada fragmento ya es una frase completa, no hay nada que coser. Subirlo no arregla un mal corte, solo gasta contexto.
3. **216 fragmentos con el JSON crudo.** El divisor no sabe qué es un objeto: corta por comas y partes iguales, y deja pedazos que empiezan con una URL suelta. Ese texto es inservible para buscar.

Ese contraste es la lección del capítulo: **el divisor no arregla los datos**. Si guardas JSON crudo, vas a obtener basura finamente cortada.

## Por qué no basta con «subir el chunk_size»

Podrías pensar: si el problema es que se corta, hago los fragmentos más grandes. Y sí, eso lo evita, hasta que el fragmento ya no cabe en el contexto del modelo, o hasta que pagas por enviar seis Pokémon cuando te preguntaron por uno. El tamaño y la unidad son dos decisiones distintas, y la unidad manda.

**Pruébalo tú.** Cambia `chunk_size` a 20 con el texto legible y mira cuántas ramas quedan cortadas. Después vuelve a 60. El número de fragmentos cambia; la regla «una rama por línea» es la que evita el corte.

## La conexión con el capítulo 12

Si te quedaste pensando «entonces por qué la API devuelve JSON», buena pregunta. La respuesta está en el capítulo 12: los datos se descargan como JSON, pero **antes de indexar** se convierten a texto que un humano (y un modelo) puede leer. Este capítulo es la razón de ese paso.

Referencias: [PokéAPI](https://pokeapi.co/docs/v2) · [Text splitters](https://docs.langchain.com/oss/python/langchain/splitters)

[← 07. Cómo partir una ficha Pokémon en fragmentos útiles](07-divisor-caracteres.md) · [Índice](index.md) · [09. Buscar un Pokémon cuando se te olvidó el nombre](09-embeddings.md) →
