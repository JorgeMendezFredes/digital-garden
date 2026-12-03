---
title: "00. Preparar el laboratorio"
aliases:
  - ./preparar-laboratorio
description: Cómo ejecutar los notebooks de LangChain con PokéAPI.
---

[Volver al índice](index.md)

Abre el [repositorio del laboratorio en GitHub](https://github.com/JorgeMendezFredes/pokedex-tutorial-langchain) para consultar el código y los notebooks. Para ejecutarlos en tu equipo, clona el repositorio o [descárgalo como ZIP](https://github.com/JorgeMendezFredes/pokedex-tutorial-langchain/archive/refs/heads/main.zip). Los notebooks están en `aprendizaje/laboratorio/`. Sus funciones compartidas están en `src/pokedex_langchain/laboratorio.py`.

## Abrir en VS Code

Usa Python 3.11 o superior (probado en 3.14) y las extensiones Python y Jupyter. Abre la raíz del repositorio en VS Code. Si descargaste el ZIP, extráelo y abre la carpeta que contiene `README.md`. Crea el entorno virtual desde esa carpeta.

```bash
python -m venv .venv
source .venv/bin/activate
python -m pip install -e . -r aprendizaje/laboratorio/requirements.txt
```

En PowerShell la activación es `.\.venv\Scripts\Activate.ps1`. El comando instala el paquete `pokedex_langchain` en `.venv`. En VS Code, selecciona ese mismo kernel y ejecuta el notebook de arriba abajo. También puedes usar JupyterLab en el mismo entorno si lo tienes instalado.

## Credenciales y conexiones

Copia `.env.example` a `.env` **en la raíz del repositorio**, junto a `README.md`. Todos los notebooks comparten ese archivo. Completa la clave del proveedor que quieras usar.

| Proveedor | Variable | Embeddings |
| --- | --- | --- |
| DeepSeek | `DEEPSEEK_API_KEY` | vectores locales |
| OpenAI | `OPENAI_API_KEY` | sí |
| OpenRouter | `OPENROUTER_API_KEY` | sí |

El laboratorio selecciona el proveedor a partir de la clave y pasa a LangChain su modelo y URL predeterminados. Si completas varias claves, selecciona el proveedor con `POKEDEX_PROVIDER`. Puedes cambiar el modelo con `OPENAI_MODEL`, la URL con `OPENAI_BASE_URL` y el modelo de embeddings con `OPENAI_EMBEDDING_MODEL`. Para otra API compatible con OpenAI, rellena `OPENAI_API_KEY`, `OPENAI_BASE_URL` y `OPENAI_MODEL` con los valores que te dio ese servicio.

Con el `.env` sin claves, puedes usar el **modo demo** con respuestas y vectores simulados. Los datos de PokéAPI se siguen consultando por HTTPS. Guarda tus credenciales en ese archivo local y reinicia el kernel si lo editas. Para comprobar el proveedor activo, ejecuta esta celda en cualquier notebook del laboratorio.

```python
from pokedex_langchain.laboratorio import modo
modo()      # 'deepseek', 'openai', 'openrouter' o 'demo'
```

Las llamadas reales a modelos y embeddings pueden generar cargos. Los capítulos 1 y 4 a 8 usan Python y PokéAPI directamente.

## Dos modos, y por qué conviene conocerlos

| | **con proveedor** | **demo** (sin clave) |
|---|---|---|
| Modelo de chat | el que elegiste | reglas simples sobre los mensajes |
| Embeddings | del proveedor | bolsa de palabras determinista |
| Qué enseña | la respuesta de un modelo real | el mecanismo: qué se envía, qué se recupera, qué se devuelve |
| Qué **no** enseña | — | no entiende significado, y el texto lo dice |

El modo demo no finge: cuando una respuesta es simulada, empieza con `(demo)`. Si un capítulo te parece raro sin clave, vuelve a ejecutarlo con clave y compara.

## Ejecutar Falcon

Para el capítulo 22, instala las dependencias adicionales en el mismo entorno.

```bash
python -m pip install -r aprendizaje/laboratorio/requirements-local.txt
```

La primera ejecución descarga los pesos. Reserva espacio de disco y memoria. El notebook usa CPU y el tiempo depende del equipo.

## Revisar los resultados

Las notas indican qué observar y qué debería aparecer. El texto del modelo puede variar. Conserva la URL de la ficha y contrasta la salida con la fuente cuando el ejercicio corresponda a una consulta factual.
