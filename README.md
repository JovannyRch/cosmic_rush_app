# Cosmic Rush 🚀

Juego móvil minimalista donde controlas un punto de energía en una carrera infinita cósmica.

## 📋 Requisitos Previos

- Flutter SDK ^3.7.0
- Dart ^3.7.0
- Node.js 20+ (para Cloud Functions)
- Cuenta de Firebase

---

## 🔥 Configuración de Firebase

### 1. Crear Proyecto en Firebase Console

Ve a [Firebase Console](https://console.firebase.google.com/) y:

1. Crea un nuevo proyecto (o usa uno existente)
2. Activa **Authentication** → Sign-in method → **Anonymous** ✅
3. Activa **Firestore Database** en modo pruebas (cambiaremos las reglas después)
4. Opcional: Activa **Google Analytics**

### 2. Configurar FlutterFire en el Proyecto

Ejecuta en la terminal del proyecto:

```bash
# Configurar Firebase (selecciona tu proyecto)
flutterfire configure

# Cuando termine, verás que se creó:
# - lib/firebase_options.dart
# - android/app/google-services.json
# - ios/Runner/GoogleService-Info.plist
```

Selecciona las plataformas que necesites:

- ✅ Android
- ✅ iOS
- ✅ Web (opcional)
- ✅ macOS (opcional)

### 3. Desplegar Firestore Rules e Indexes

```bash
# Inicializar Firebase CLI (si no lo has hecho)
firebase login

# Desplegar reglas e índices
firebase deploy --only firestore:rules,firestore:indexes
```

### 4. Desplegar Cloud Functions

```bash
cd functions
npm install
npm run build
cd ..
firebase deploy --only functions
```

---

## 🚀 Ejecutar el Proyecto

```bash
# Obtener dependencias
flutter pub get

# Ejecutar en dispositivo/emulador
flutter run

# O modo release
flutter run --release
```

---

## 📁 Estructura del Proyecto

```
lib/
  game/
    models/         - Estados y configuración del juego
    engine/         - Lógica del motor de juego
    renderer/       - CustomPainters (estrellas, jugador)
    widgets/        - Widgets de UI (GameWidget, HUD)
  services/
    models/         - Modelos de datos (ScoreEntry, GhostRun)
    *_service.dart  - Servicios de Firebase
  main.dart         - Entry point

functions/
  src/index.ts      - Cloud Functions (anti-cheat, leaderboard reset)

firestore.indexes.json  - Índices compuestos
firestore.rules         - Security rules
firebase.json           - Configuración Firebase
```

---

## 🎮 Mecánica del Juego

- **Tap** → Aumenta velocidad
- **Drag** → Frena progresivamente
- **Combo** → Mantén taps constantes (< 800ms)
- **Multiplicador** → Aumenta con combo (hasta x5.0)
- **3 Modos**: 1 min, 3 min, infinito

---

## 🔒 Anti-Cheat

Validación en cliente + servidor:

- Límite de 15 taps/segundo
- Validación de velocidad máxima
- Validación de score teórico
- Detección de valores imposibles

---

## 📊 Leaderboards

3 períodos independientes:

- **Diario** (reset automático 00:00 UTC)
- **Semanal** (reset automático lunes 00:00 UTC)
- **Histórico** (all-time)

---

## 👻 Sistema Ghost

- Se graban los mejores runs (velocity snapshots cada 0.5s)
- Aparecen ghosts cercanos a tu score actual
- Compite contra runs reales de otros jugadores

---

## 🛠️ Desarrollo

```bash
# Análisis de código
flutter analyze

# Formatear código
dart format lib/

# Generar build
flutter build apk --release
flutter build ios --release
```

---

## 📝 Próximos Pasos (Roadmap)

- [ ] Sistema multilenguaje (i18n)
- [ ] UI de leaderboards
- [ ] Animaciones de ghosts en pantalla
- [ ] Integración de AdMob (rewarded ads)
- [ ] Detección automática de país
- [ ] Efectos de sonido

---

## 📄 Licencia

Proyecto privado - MVP en desarrollo
