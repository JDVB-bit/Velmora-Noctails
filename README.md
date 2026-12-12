# Velmora Noctails

Juego de Roblox ambientado en una academia de magia misteriosa. Incluye modo historia individual, duelos contra otros jugadores, duelos contra bots y un modo competitivo con ranking.

> **Estado:** en desarrollo (Fase 1: núcleo del duelo).

---

## Índice

1. [Cómo trabajamos](#cómo-trabajamos)
2. [Requisitos](#requisitos)
3. [Instalación de herramientas](#instalación-de-herramientas)
4. [Comandos principales](#comandos-principales)
5. [Conectar con Roblox Studio](#conectar-con-roblox-studio)
6. [Pruebas automáticas](#pruebas-automáticas)
7. [Estructura del proyecto](#estructura-del-proyecto)
8. [Reglas del proyecto](#reglas-del-proyecto)
9. [Flujo de trabajo con contratos](#flujo-de-trabajo-con-contratos)
10. [Solución de problemas](#solución-de-problemas)

---

## Cómo trabajamos

| Rol | Quién | Qué hace |
|---|---|---|
| Arquitecto | Claude | Diseño, contratos, criterios de aceptación y revisión de informes |
| Programador y tester técnico | OpenCode | Escribe el código en Luau y ejecuta lint, compilación y pruebas automáticas |
| Director de jugabilidad | El dueño del proyecto | Juega en Roblox Studio y evalúa cómo se siente el juego |

OpenCode **no puede** comprobar la jugabilidad ni el comportamiento real dentro de Roblox. Todo lo que dependa de eso se marca como `NEEDS HUMAN PLAYTEST` en los informes.

---

## Requisitos

- [Roblox Studio](https://create.roblox.com/) instalado y con sesión iniciada.
- [Git](https://git-scm.com/).
- [Visual Studio Code](https://code.visualstudio.com/) (recomendado) o el editor que prefieras.
- [Rokit](https://github.com/rojo-rbx/rokit), el gestor de herramientas que instala todo lo demás.
- **Windows:** [Git Bash](https://git-scm.com/) o WSL para ejecutar los scripts `.sh`.
- **macOS / Linux:** una terminal con `bash`.

---

## Instalación de herramientas

1. Instala **Rokit** siguiendo las instrucciones oficiales de su repositorio (`https://github.com/rojo-rbx/rokit`) y reinicia la terminal.

2. En la carpeta del proyecto, instala las herramientas definidas en `rokit.toml`:

   ```bash
   rokit install
   ```

   Si Rokit pide confiar en alguna herramienta, acepta. Esto instala:

   | Herramienta | Para qué sirve |
   |---|---|
   | `rojo` | Sincroniza el código del disco con Roblox Studio y compila el proyecto |
   | `selene` | Análisis estático (lint) de Luau |
   | `stylua` | Formateo automático del código |
   | `lune` | Ejecuta Luau fuera de Roblox, usado para las pruebas unitarias |

3. Verifica que todo quedó instalado:

   ```bash
   rojo --version
   selene --version
   stylua --version
   lune --version
   ```

4. Instala el **plugin de Rojo** en Roblox Studio. Opciones:
   - Desde la terminal: `rojo plugin install`
   - O desde la Creator Store de Roblox, buscando "Rojo".

---

## Comandos principales

| Comando | Qué hace |
|---|---|
| `rojo serve` | Inicia el servidor de sincronización para trabajar con Studio |
| `rojo build -o build.rbxlx` | Compila el proyecto en un archivo de lugar de Roblox |
| `stylua src tests` | Formatea el código |
| `stylua --check src tests` | Comprueba el formato sin modificar archivos |
| `selene src` | Ejecuta el análisis estático |
| `lune run scripts/test` | Ejecuta todas las pruebas unitarias |
| `bash scripts/check.sh` | **Ejecuta todo junto:** formato, lint, compilación y pruebas |

Antes de cada commit, ejecuta siempre:

```bash
bash scripts/check.sh
```

Si falla, no se hace commit.

---

## Conectar con Roblox Studio

1. En la carpeta del proyecto, inicia el servidor de Rojo:

   ```bash
   rojo serve
   ```

2. Abre Roblox Studio y crea un lugar vacío (**Baseplate**), o abre `build.rbxlx` si prefieres.
3. Abre el plugin **Rojo** (pestaña *Plugins*) y pulsa **Connect**. Debe indicar que está conectado a `localhost:34872`.
4. Pulsa **Play** (F5) para probar.
5. En la ventana *Output* deberían aparecer los mensajes de arranque:

   ```
   [Server] Velmora Noctails vX.Y.Z started
   [Client] Velmora Noctails vX.Y.Z started
   ```

6. Edita el código en tu editor; Rojo sincroniza los cambios con Studio automáticamente.

> **Importante:** el código se edita siempre en el disco (VS Code / OpenCode), no dentro de Studio. Si editas scripts dentro de Studio, Rojo los sobrescribirá.

---

## Pruebas automáticas

Las pruebas unitarias se ejecutan **sin abrir Roblox**, usando Lune.

```bash
lune run scripts/test
```

- Las pruebas viven en `tests/Logic/` y prueban los módulos puros de `src/shared/Logic/`.
- El corredor de pruebas está en `tests/TestRunner.luau` e incluye `describe`, `it` y `expect` con `toBe`, `toEqual`, `toBeNear` y `toThrow`.
- La salida muestra un resumen `PASS` / `FAIL` y el proceso termina con código distinto de cero si algo falla.

**Qué cubren las pruebas automáticas:** cálculos de daño, enfriamientos, maná, validaciones y ranking.

**Qué NO cubren (requieren prueba humana en Studio):** sensación del combate, puntería, latencia, replicación cliente-servidor, efectos visuales e interfaz.

---

## Estructura del proyecto

```
.
├── default.project.json      # Configuración de Rojo
├── rokit.toml                # Herramientas del proyecto
├── selene.toml               # Reglas de lint
├── stylua.toml               # Reglas de formato
├── AGENTS.md                 # Reglas para OpenCode (obligatorias)
├── README.md                 # Este archivo
├── docs/
│   ├── ASSETS_NEEDED.md      # Lista de assets pendientes (mapas, modelos, UI)
│   └── TEST_REPORT_TEMPLATE.md   # Plantilla de informe técnico
├── scripts/
│   ├── test.luau             # Ejecuta todas las pruebas con Lune
│   └── check.sh              # Formato + lint + compilación + pruebas
├── tests/
│   ├── TestRunner.luau
│   └── Logic/                # Pruebas de la lógica pura
└── src/
    ├── shared/               # ReplicatedStorage.Shared
    │   ├── Config.luau
    │   ├── Types.luau
    │   ├── Remotes.luau
    │   └── Logic/            # Lógica pura, sin API de Roblox
    ├── server/               # ServerScriptService.Server
    │   ├── Main.server.luau
    │   └── Services/
    └── client/               # StarterPlayerScripts.Client
        ├── Main.client.luau
        └── Controllers/
```

---

## Reglas del proyecto

Resumen de las reglas completas de `AGENTS.md`:

- **Lenguaje:** Luau con `--!strict` en todos los archivos.
- **Idioma:** código, identificadores y comentarios en inglés; textos para el jugador en español, dentro de un módulo `Locale`.
- **Servidor autoritativo:** el servidor decide daño, colisiones, enfriamientos, maná, vida, recompensas y ranking. El cliente solo envía intenciones y muestra visuales.
- **Nunca confiar en el cliente:** todo `Remote` valida tipo, rango, existencia, enfriamiento y distancia, y tiene límite de frecuencia por jugador.
- **Sin números mágicos:** daños, enfriamientos y costes viven en módulos de datos (`shared/Data`).
- **Lógica pura y testeable:** las reglas del juego viven en `shared/Logic` sin llamadas a la API de Roblox. Tiempo y aleatoriedad se inyectan. Los Services y Controllers son adaptadores finos.
- **Arquitectura:** Services (servidor) y Controllers (cliente) son ModuleScripts con `Init()` y `Start()`.
- **APIs modernas:** `task.wait`, `task.spawn` y `task.delay`. Nunca `wait()`, `spawn()` ni `delay()`.
- **Sin assets:** no se crean mapas, modelos, UI ni animaciones por código. Se usan marcadores y se anotan en `docs/ASSETS_NEEDED.md`.
- **Honestidad en los informes:** nada se marca como "verificado" si requiere ejecutar el juego en Roblox; se marca `NEEDS HUMAN PLAYTEST`.

---

## Flujo de trabajo con contratos

Cada tarea de desarrollo se entrega como un **contrato numerado** (001, 002, 003...).

1. El arquitecto entrega el contrato.
2. OpenCode lo implementa, ejecuta `scripts/check.sh` y entrega un informe técnico usando `docs/TEST_REPORT_TEMPLATE.md`.
3. El arquitecto revisa el informe contra el contrato.
4. Si es válido, el director de jugabilidad prueba en Studio y reporta cómo se siente.
5. Se aprueba, se ajusta o se pasa al siguiente contrato.

**Buenas prácticas de Git:**

- Un commit por contrato aprobado, con mensaje claro (`contrato-001: esqueleto del proyecto`).
- No hacer commit si `scripts/check.sh` falla.
- Si un contrato posterior rompe algo, se vuelve al último commit aprobado.

---

## Solución de problemas

| Problema | Posible causa y solución |
|---|---|
| `rokit: command not found` | Reinicia la terminal o revisa que la carpeta de Rokit esté en el `PATH`. |
| `rojo serve` no conecta con Studio | Comprueba que el plugin de Rojo esté instalado y que el puerto `34872` esté libre. |
| Studio no muestra los scripts | Pulsa **Connect** en el plugin de Rojo y confirma que `rojo serve` sigue ejecutándose. |
| `scripts/check.sh` falla en Windows | Ejecútalo desde Git Bash o WSL, no desde PowerShell. |
| Pruebas de Lune no encuentran módulos | Revisa que los módulos de `shared/Logic` no usen la API de Roblox y que las rutas de `require` sean correctas. |
| Cambios hechos en Studio desaparecen | Es lo esperado: Rojo sobrescribe lo de Studio. Edita siempre en el disco. |

---

## Licencia y créditos

Proyecto privado en desarrollo. Todos los nombres, hechizos, casas y personajes son originales y no deben copiar ninguna franquicia existente.
