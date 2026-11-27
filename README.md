# INVERSA 15 — aplicación Android demo

Aplicación Flutter de demostración con diseño fintech premium.

## Incluye
- Inicio con billetera virtual de demostración.
- Recargas ficticias seleccionables.
- Participación/inversión simulada de monto fijo.
- Historial local de movimientos.
- Catálogo de proyectos ilustrativos.
- Perfil y avisos de entorno demo.
- Compilación de APK mediante GitHub Actions.

## Importante
Esta versión no está conectada a bancos, pasarelas de pago ni cuentas reales. No recibe depósitos, no permite retiros reales, no custodia dinero y no ofrece rentabilidades. Los saldos y proyectos son ficticios y se almacenan únicamente en memoria del dispositivo; se reinician al cerrar la aplicación.

No habilites dinero real ni promociones inversiones sin asesoría jurídica especializada y sin contar con una estructura autorizada y controles financieros apropiados.

## Compilar desde GitHub
1. Crea un repositorio privado llamado `inversa15-app`.
2. Sube todos los archivos y carpetas de este ZIP conservando las rutas.
3. Usa la rama `main`.
4. Abre la pestaña **Actions** y selecciona `Construir APK INVERSA 15`.
5. Pulsa **Run workflow** si no se ha ejecutado automáticamente.
6. Cuando termine, abre la ejecución y descarga el artefacto `INVERSA15-APK-DEMO`.
7. Extrae el ZIP del artefacto e instala `app-debug.apk` en un Android de prueba.

## Compilar localmente
Requiere Flutter SDK y Android SDK:
```bash
flutter pub get
flutter analyze
flutter build apk --debug
```

## Estructura
```text
inversa15-premium/
├── .github/workflows/android.yml
├── lib/main.dart
├── pubspec.yaml
└── README.md
```
