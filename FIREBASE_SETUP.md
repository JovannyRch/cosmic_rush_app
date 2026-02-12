# 🔥 Guía de Configuración de Firebase

## Opción A: Script Automático (Recomendado)

```bash
./setup_firebase.sh
```

Este script hará todo automáticamente. Solo sigue las instrucciones en pantalla.

---

## Opción B: Configuración Manual

### 1️⃣ Crear Proyecto en Firebase Console

1. Ve a **[Firebase Console](https://console.firebase.google.com/)**
2. Crea un nuevo proyecto o selecciona uno existente
3. **Activa Authentication:**
   - Ve a **Build > Authentication**
   - Click **Get Started**
   - En **Sign-in method**, activa **Anonymous** ✅
4. **Activa Firestore:**
   - Ve a **Build > Firestore Database**
   - Click **Create database**
   - Inicia en **modo de prueba** (cambiaremos las reglas después)
   - Selecciona tu ubicación preferida

---

### 2️⃣ Configurar FlutterFire CLI

```bash
# Instalar FlutterFire CLI (si no lo tienes)
dart pub global activate flutterfire_cli

# Configurar Firebase en el proyecto
flutterfire configure
```

Durante `flutterfire configure`:

- Selecciona tu proyecto de Firebase
- Selecciona las plataformas: **Android**, **iOS**, **Web** (opcional)
- Espera a que genere los archivos de configuración

Archivos generados:

- ✅ `lib/firebase_options.dart`
- ✅ `android/app/google-services.json`
- ✅ `ios/Runner/GoogleService-Info.plist`

---

### 3️⃣ Actualizar main.dart

Descomenta estas líneas en `lib/main.dart`:

```dart
// ANTES:
// import 'firebase_options.dart';
// ...
// options: DefaultFirebaseOptions.currentPlatform,

// DESPUÉS:
import 'firebase_options.dart';
// ...
options: DefaultFirebaseOptions.currentPlatform,
```

---

### 4️⃣ Desplegar Firestore Rules e Indexes

```bash
# Login en Firebase (si no lo has hecho)
firebase login

# Desplegar rules e indexes
firebase deploy --only firestore:rules,firestore:indexes
```

Esto creará:

- 3 colecciones: `leaderboard_daily`, `leaderboard_weekly`, `leaderboard_all_time`
- 1 colección: `ghosts`
- 10 índices compuestos optimizados
- Security rules que permiten lectura pública pero escritura solo del dueño

---

### 5️⃣ Desplegar Cloud Functions

```bash
cd functions

# Instalar dependencias
npm install

# Compilar TypeScript
npm run build

# Volver a la raíz
cd ..

# Desplegar
firebase deploy --only functions
```

Esto desplegará 3 funciones:

- `submitScore` (callable) - Validación anti-cheat y guardado de scores
- `resetDailyLeaderboard` (scheduled) - Reset automático a las 00:00 UTC
- `resetWeeklyLeaderboard` (scheduled) - Reset automático los lunes 00:00 UTC

---

### 6️⃣ Verificar Instalación

```bash
# Obtener dependencias
flutter pub get

# Verificar análisis
flutter analyze

# Ejecutar en emulador/dispositivo
flutter run
```

**Observa los logs:**

```
✅ Firebase init successful
✅ Anonymous sign-in successful
✅ Score submitted successfully
```

---

## 📊 Verificar en Firebase Console

### Authentication

- Ve a **Build > Authentication > Users**
- Deberías ver usuarios anónimos creándose automáticamente

### Firestore

- Ve a **Build > Firestore Database**
- Verifica las colecciones:
  - `leaderboard_daily`
  - `leaderboard_weekly`
  - `leaderboard_all_time`
  - `ghosts`

### Functions

- Ve a **Build > Functions**
- Verifica que las 3 funciones estén desplegadas
- Revisa los logs de ejecución

---

## 🐛 Troubleshooting

### Error: "Firebase not initialized"

- Verifica que `flutterfire configure` se haya ejecutado correctamente
- Verifica que `firebase_options.dart` exista en `lib/`
- Verifica que las líneas estén descomentadas en `main.dart`

### Error: "Permission denied" en Firestore

- Verifica que las rules se hayan desplegado: `firebase deploy --only firestore:rules`
- Verifica que el usuario esté autenticado anónimamente

### Functions no se ejecutan

- Verifica que el plan de Firebase sea **Blaze** (pay-as-you-go) para usar Cloud Functions
- Verifica los logs: `firebase functions:log`

### Error de índices en Firestore

- Firestore te dará un link directo para crear el índice faltante
- O desplega manualmente: `firebase deploy --only firestore:indexes`

---

## 🧪 Modo Desarrollo Sin Firebase

Si quieres desarrollar sin configurar Firebase (modo offline):

El juego funcionará normalmente pero:

- ❌ No guardará scores
- ❌ No habrá leaderboards
- ❌ No habrá ghosts
- ✅ El gameplay funcionará completamente

Los errores de Firebase se mostrarán en debug pero no crashean la app.

---

## 📝 Próximos Pasos

Una vez configurado Firebase:

1. Juega algunas partidas
2. Verifica en Firestore que los scores se guarden
3. Observa los logs de las Cloud Functions
4. ¡Continúa con el desarrollo! (i18n, leaderboards UI, etc.)
