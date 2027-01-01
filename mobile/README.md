# Master Player — aplicación Flutter

Este proyecto genera la aplicación Android para teléfonos y Android TV, además de la versión de escritorio para Windows.

## Plataformas de esta compilación

- Android móvil: APK Android.
- Android TV: el mismo APK Android, con entrada de launcher para TV; se irá adaptando la navegación con control remoto.
- Windows: aplicación de escritorio empaquetada como ZIP.

## Compilación local

Instala Flutter estable y activa las plataformas correspondientes.

```bash
cd mobile
flutter create . --platforms=android,windows --org com.masterplayer
flutter pub get
flutter build apk --release
flutter build windows --release
```

La automatización de GitHub Actions ejecuta la generación de los proyectos de plataforma y publica los artefactos al lanzar un workflow.

La versión Android para TV y móvil comparte APK inicialmente. Samsung Tizen y LG webOS requieren clientes separados y no se generan con este flujo.
