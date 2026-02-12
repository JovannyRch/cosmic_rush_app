Excelente.
Ahora vamos a convertir tu idea en un **documento profesional de referencia (tipo Game Design + Technical Spec)** que puedas usar como:

- Contexto permanente para tu agente IA
- Base para desarrollo
- Documento de visión del producto
- Guía para no desviarte del MVP

Te lo estructuro en secciones claras.

---

# 📘 DOCUMENTO DE REFERENCIA – MVP

## Proyecto: (Nombre temporal) **Cosmic Rush**

---

# 1️⃣ VISIÓN DEL PRODUCTO

## Concepto

Juego móvil casual en orientación portrait donde el jugador controla un punto de energía fijo en pantalla mientras el universo se mueve hacia abajo.

El objetivo es generar la mayor cantidad de puntos manteniendo un ritmo constante de taps.

Es una carrera infinita global con leaderboards y sistema de ghosts.

---

## Filosofía

- Minimalista
- Elegante
- Oscuro
- Casual viral
- “Una partida más”

No debe sentirse complejo ni saturado.

---

# 2️⃣ MECÁNICA DEL JUEGO

## Orientación

- Portrait
- Juego con 1 o 2 dedos

---

## Sistema Base

Variables principales:

- velocity
- combo
- distance
- score
- drag (resistencia)

---

## Loop de juego

Cada frame:

```
velocity -= drag
distance += velocity
score += velocity * multiplier
```

Cada tap:

```
velocity += impulse
combo += 1
```

Si pasan X ms sin tap:

```
combo = 0
```

Mientras mayor combo:

- El multiplicador aumenta ligeramente
- El glow del punto aumenta

---

## Pérdida

No hay “game over” tradicional.

Modos:

- 1 minuto
- 3 minutos
- Infinito (termina cuando usuario deja de jugar)

---

# 3️⃣ SISTEMA DE PUNTUACIÓN

Ranking basado en:

- Score total
- Bonus por combo máximo
- Bonus por consistencia

Distance es métrica secundaria visual.

Leaderboard se ordena por score.

---

# 4️⃣ SISTEMA GHOST (MVP)

- Se guardan los mejores runs
- Cuando el jugador se acerca a un score cercano:
  - Aparece ghost
  - Se muestra nombre y bandera
  - Si lo supera → animación breve

No es realtime en MVP.

---

# 5️⃣ DISEÑO VISUAL

## Estilo

Minimal oscuro elegante.

---

## Fondo

Gradiente vertical:

- Negro profundo
- Azul espacial (#0B1C2D aprox)
- Estrellas pequeñas sutiles

Progresión cósmica por distancia:

- Más densidad estelar
- Nebulosas suaves
- Planetas pequeños

Transiciones suaves.

---

## Jugador

- Punto blanco brillante
- Glow dinámico según combo
- Estela sutil

---

## UI

Top:

- Posición actual
- Score

Bottom:

- Barra minimal de combo

Pantalla limpia.
Sin clutter.

---

## Tipografía

- Sans serif moderna
- Inter / Montserrat
- Espaciado amplio

---

# 6️⃣ MONETIZACIÓN

Solo Rewarded Ads (MVP)

Opciones:

1. Multiplicar score x2 al final
2. Recuperar combo perdido
3. Boost inicial

Nunca obligatorios.

Sin banners.

---

# 7️⃣ MULTI-LENGUAJE

Idiomas iniciales sugeridos:

- Español
- Inglés

Arquitectura i18n:

- Flutter intl
- Archivos ARB
- Keys semánticas (no textos directos)

Ejemplo:

```
game.start
game.retry
game.score
game.youPassed
game.almostTopTen
ads.multiplyScore
```

No hardcodear textos.

Preparar para expansión futura.

---

# 8️⃣ ARQUITECTURA TÉCNICA

## Frontend

Flutter

- CustomPainter para renderizado
- Game loop a 60fps
- Provider / Riverpod para estado

---

## Backend

Firebase:

- Auth anónima
- Firestore:
  - collection: scores
  - collection: ghosts

- Cloud Functions:
  - Reset leaderboard diario/semanal
  - Validación anti-cheat

---

## Analytics

Firebase Analytics:

Eventos clave:

- session_start
- mode_selected
- run_finished
- rewarded_viewed
- ghost_overtaken
- leaderboard_opened

---

# 9️⃣ SEGURIDAD / ANTI-CHEAT

- Limitar taps por segundo
- Validar score en backend
- Detectar velocidad imposible
- Validar duración real del run

Nunca confiar solo en cliente.

---

# 🔟 ROADMAP MVP

Fase 1:

- Core mechanic
- UI minimal
- Modo 1 minuto

Fase 2:

- Leaderboard
- Ghost system

Fase 3:

- Rewarded ads
- Multilenguaje

---

# 🧠 CONTEXTO PARA EL AGENTE IA

El agente debe:

- Mantener estilo minimalista oscuro elegante
- Evitar saturación visual
- Priorizar rendimiento (60fps)
- Evitar complejidad innecesaria
- Mantener código escalable
- Preparar todo para multilenguaje
- No romper arquitectura limpia

---

---

# 🔥 PROMPTS PARA TU AGENTE IA

Aquí te dejo prompts listos para usar.

---

## 🎮 Prompt 1 – Crear motor del juego

```
Actúa como desarrollador senior en Flutter especializado en juegos 2D optimizados.

Crea el motor base de un juego portrait minimalista donde:

- Hay un punto fijo en pantalla
- El fondo se mueve hacia abajo
- Cada tap aumenta la velocidad
- Existe drag progresivo
- Hay combo si los taps son constantes
- Se renderiza a 60fps usando CustomPainter
- Debe estar optimizado para rendimiento

Mantén arquitectura limpia y separa lógica de renderizado.
No agregues UI innecesaria.
```

---

## 🌍 Prompt 2 – Sistema de leaderboard Firebase

```
Actúa como arquitecto backend experto en Firebase y Flutter.

Diseña la estructura óptima de Firestore para:

- Leaderboard diario
- Leaderboard semanal
- Leaderboard histórico
- Sistema ghost

Incluye:
- Estructura de colecciones
- Índices recomendados
- Cloud Functions necesarias
- Estrategia anti-cheat
```

---

## 🌎 Prompt 3 – Sistema i18n

```
Actúa como experto en internacionalización Flutter.

Configura el sistema multilenguaje usando ARB files.

Requisitos:
- Soporte para español e inglés
- Preparado para agregar más idiomas
- Keys semánticas limpias
- Sin textos hardcodeados
- Estructura escalable
```

---

## 🎨 Prompt 4 – UI Minimalista Elegante

```
Actúa como diseñador UI/UX senior especializado en juegos minimalistas.

Diseña un layout portrait para un juego 2D oscuro elegante con:

- Punto brillante fijo
- Fondo espacial dinámico
- UI minimal
- Barra de combo
- Score visible
- Animaciones sutiles

No uses elementos saturados ni colores chillones.
```

---

## 💰 Prompt 5 – Integración Rewarded Ads

```
Actúa como experto en monetización mobile.

Integra Google AdMob Ads en Flutter para, puedes ocupar intertitial/intertitial rewarded o un banner simple, según consideres sea lo mmejor

- Multiplicar score al final
- Recuperar combo
- Boost inicial

Debe:
- No romper experiencia
- Manejar estados de carga
- Pre-cargar anuncio
- Manejar errores
```
