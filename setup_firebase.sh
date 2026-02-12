#!/bin/bash

echo "🚀 Configurando Firebase para Cosmic Rush..."
echo ""

# Colores
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
NC='\033[0m' # No Color

# 1. Verificar FlutterFire CLI
echo "📦 Verificando FlutterFire CLI..."
if ! dart pub global list | grep -q "flutterfire_cli"; then
    echo -e "${YELLOW}FlutterFire CLI no encontrado. Instalando...${NC}"
    dart pub global activate flutterfire_cli
else
    echo -e "${YELLOW}Actualizando FlutterFire CLI para Dart 3.7.0...${NC}"
    dart pub global activate flutterfire_cli
    echo -e "${GREEN}✓ FlutterFire CLI actualizado${NC}"
fi

echo ""
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo ""

# Asegurar que el PATH incluye pub-cache
export PATH="$PATH":"$HOME/.pub-cache/bin"

# 2. Configurar FlutterFire
echo "🔥 Configurando FlutterFire..."
echo -e "${YELLOW}IMPORTANTE: Selecciona tu proyecto de Firebase cuando lo pida${NC}"
echo ""
read -p "Presiona ENTER para continuar..."

# Usar el comando completo de dart pub global
dart pub global run flutterfire_cli:flutterfire configure

if [ $? -ne 0 ]; then
    echo -e "${RED}❌ Error en la configuración de FlutterFire${NC}"
    exit 1
fi

echo ""
echo -e "${GREEN}✓ FlutterFire configurado correctamente${NC}"
echo ""

# 3. Actualizar main.dart
echo "📝 Descomentando imports en main.dart..."

# Descomentar import de firebase_options
sed -i.bak "s|// import 'firebase_options.dart';|import 'firebase_options.dart';|g" lib/main.dart

# Descomentar options
sed -i.bak "s|// options: DefaultFirebaseOptions.currentPlatform,|options: DefaultFirebaseOptions.currentPlatform,|g" lib/main.dart

# Eliminar backup
rm -f lib/main.dart.bak

echo -e "${GREEN}✓ main.dart actualizado${NC}"
echo ""

# 4. Firebase CLI
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo ""
echo "🔥 Verificando Firebase CLI..."

if ! command -v firebase &> /dev/null; then
    echo -e "${YELLOW}Firebase CLI no encontrado.${NC}"
    echo "Instálalo con: npm install -g firebase-tools"
    echo "Luego ejecuta: firebase login"
    echo ""
    echo -e "${YELLOW}⚠️  Omitiendo deploy de Firestore rules y Functions${NC}"
else
    echo -e "${GREEN}✓ Firebase CLI encontrado${NC}"
    echo ""
    
    # Login
    echo "🔐 Verificando login..."
    firebase projects:list &> /dev/null
    
    if [ $? -ne 0 ]; then
        echo -e "${YELLOW}No has iniciado sesión. Ejecutando firebase login...${NC}"
        firebase login
    else
        echo -e "${GREEN}✓ Ya estás logueado${NC}"
    fi
    
    echo ""
    echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
    echo ""
    
    # Seleccionar proyecto
    echo "🎯 Seleccionando proyecto de Firebase..."
    firebase use --add
    
    if [ $? -ne 0 ]; then
        echo -e "${RED}❌ Error al seleccionar proyecto${NC}"
        exit 1
    fi
    
    echo ""
    echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
    echo ""
    
    # Deploy Firestore rules/indexes
    echo "📤 Desplegando Firestore rules e indexes..."
    firebase deploy --only firestore:rules,firestore:indexes
    
    if [ $? -eq 0 ]; then
        echo -e "${GREEN}✓ Firestore rules e indexes desplegados${NC}"
    else
        echo -e "${RED}❌ Error al desplegar rules/indexes${NC}"
    fi
    
    echo ""
    echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
    echo ""
    
    # Cloud Functions
    read -p "¿Desplegar Cloud Functions ahora? (y/n) " -n 1 -r
    echo
    if [[ $REPLY =~ ^[Yy]$ ]]; then
        echo "📦 Instalando dependencias de Functions..."
        cd functions
        npm install
        
        echo "🔨 Compilando TypeScript..."
        npm run build
        
        cd ..
        echo "📤 Desplegando Functions..."
        firebase deploy --only functions
        
        if [ $? -eq 0 ]; then
            echo -e "${GREEN}✓ Cloud Functions desplegadas${NC}"
        else
            echo -e "${RED}❌ Error al desplegar Functions${NC}"
        fi
    else
        echo -e "${YELLOW}⚠️  Functions no desplegadas. Hazlo manualmente después.${NC}"
    fi
fi

echo ""
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo ""
echo -e "${GREEN}✅ ¡Configuración completada!${NC}"
echo ""
echo "Próximos pasos:"
echo "  1. Activa Authentication > Anonymous en Firebase Console"
echo "  2. Ejecuta: flutter run"
echo "  3. ¡Juega y observa los logs!"
echo ""
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
