---
title: "LangChain con PokéAPI"
description: "Construye una Pokédex conversacional en 23 entradas, con Python, LangChain y datos de PokéAPI."
tags:
  - langchain
  - pokeapi
---

Una Pokédex normal encuentra el nombre exacto. La nuestra terminará respondiendo pistas, recordando a qué Pokémon nos referimos y consultando sus propias fuentes. El primer reto: **¿cuáles son las evoluciones directas de Eevee?**

Lee la serie desde el navegador. Cada artículo intercalará explicación, Python y el resultado que puedes esperar. El código y los notebooks están en el [repositorio del laboratorio en GitHub](https://github.com/JorgeMendezFredes/pokedex-tutorial-langchain).

> **Se puede leer sin instalar nada, y ejecutar sin pagar nada.** Cada capítulo muestra la salida real del notebook. Y si abres los ejemplos, el laboratorio carga el proveedor configurado en el `.env` de la raíz: sin clave funciona en **modo demo**, con respuestas y vectores simulados que dejan ver el mecanismo completo sin costo. Los datos de PokéAPI son reales en los dos modos.

- [00. Preparar el laboratorio](00-preparar-laboratorio.md) — Instalar las dependencias y configurar el entorno.

## 1. Encender la Pokédex · Prompts, modelos y documentos

- [01. ¿Y si mi Pokédex pudiera conversar?](01-reto-eevee.md) — La pregunta guía.

- [02. De una pregunta a una respuesta de la Pokédex](02-flujo-chatbot.md) — Obtener una ficha.

- [03. De texto libre a una ficha Pokémon](03-salida-estructurada.md) — Definir el contrato.

- [04. ¿De dónde saca sus datos la Pokédex?](04-ingesta.md) — De la respuesta HTTP al archivo.

- [05. Una tabla de Pokémon que el chatbot pueda leer](05-csv.md) — Escribir una fila por Pokémon.

- [06. El mismo Pokémon en cuatro formatos](06-formatos.md) — Preparar las muestras.

- [07. Cómo partir una ficha Pokémon en fragmentos útiles](07-divisor-caracteres.md) — Separar por línea.

- [08. Cómo evitar que una evolución quede cortada a la mitad](08-divisor-recursivo.md) — Comparar dos divisiones.

## 2. Buscar por significado · Embeddings y almacenes vectoriales

- [09. Buscar un Pokémon cuando se te olvidó el nombre](09-embeddings.md) — Vectorizar y comparar.

- [10. Dos formas de medir parecido, dos maneras de contar](10-comparar-embeddings.md) — Medir cada modelo por separado.

- [11. La biblioteca Pokémon que busca por similitud](11-almacen-vectorial.md) — Indexar fichas con metadatos.

- [12. Del JSON de PokéAPI a una búsqueda semántica](12-ingesta-semantica.md) — Generar dos documentos.

## 3. Responder con evidencia · Recuperadores y cadenas

- [13. El bibliotecario que trae justo las fichas que necesitas](13-retriever.md) — Recuperar contexto.

- [14. Cómo poner a trabajar juntos al buscador y al modelo](14-cadena-rag.md) — Armar una cadena de recuperación y respuesta.

- [15. Dos pasos para una misión o todas las fichas en un prompt](15-secuencial-y-stuff.md) — Pasar un resultado a otro paso.

- [16. ¿Leer las fichas una por una o repartir la pega?](16-refine-map-reduce.md) — Actualizar un resumen en orden.

- [17. Un episodio Pokémon escrito en dos pasos](17-laboratorio-secuencial.md) — Generar una sinopsis.

## 4. Recordar y actuar · Memoria, herramientas y agentes

- [18. ¿Y cuándo evoluciona? Cómo sabe la Pokédex de quién hablas](18-memory.md) — Comparar una pregunta sola y con historial.

- [19. Probé cuatro formas de recordarle a la Pokédex lo que hablamos](19-comparar-memorias.md) — Preparar el historial y sus variantes.

- [20. Tu Pokédex puede elegir qué herramienta usar](20-herramientas.md) — Pedir una llamada de herramienta.

- [21. La misión del agente de la Pokédex](21-agente.md) — Comparar y continuar en el mismo hilo.

- [22. Una Pokédex con un modelo que corre en tu computador](22-falcon-local.md) — Pasar la ficha a Falcon.

- [23. Cerrar el círculo con la pregunta de Eevee](23-reto-final.md) — Contrastar la respuesta del agente con la fuente del capítulo 1.
