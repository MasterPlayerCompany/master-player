# Master Player

Aplicación multiplataforma para acceder a televisión en vivo, películas y series desde servidores configurados por el administrador.

## Flujo de la aplicación

1. El usuario abre Master Player.
2. Selecciona una tarjeta de servidor.
3. La aplicación muestra una pantalla de conexión y carga.
4. El catálogo se carga sin pedir URL, usuario ni contraseña al usuario final.

Actualmente hay un servidor configurado en la lista: **Servidor principal**.

## Arquitectura

- Aplicación: Flutter y Dart.
- Reproducción: media_kit.
- Backend: rutas API de Next.js.
- Proveedor de contenido: Xtream Codes autorizado.
- Credenciales del proveedor: variables privadas del servidor; nunca deben incluirse en la app ni en Git.

## Configuración privada del backend

Configura estas variables en el proveedor donde despliegues el backend Next.js:

- `XTREAM_BASE_URL`: URL base del proveedor.
- `XTREAM_USERNAME`: usuario Xtream.
- `XTREAM_PASSWORD`: contraseña Xtream.

El archivo `.env.example` muestra los nombres de las variables. No copies credenciales reales a ese archivo ni las subas a GitHub.

Rutas implementadas:

- `GET /api/servers`: lista de servidores disponibles.
- `GET /api/servers/primary`: comprueba la conexión con el servidor principal.
- `GET /api/catalog?type=live|movies|series`: obtiene el catálogo.
- `GET /api/stream/live/:id` y `GET /api/stream/movie/:id?ext=mp4`: proxy de reproducción para no enviar las credenciales Xtream a la aplicación.

## Configurar la aplicación móvil y de escritorio

La app necesita conocer la URL pública HTTPS del backend. En GitHub, crea una variable de Actions llamada `MASTER_PLAYER_API_URL` con esa URL (sin una barra final). El workflow la incorpora en las compilaciones Android y Windows.

Para compilar manualmente:

```bash
cd mobile
flutter pub get
flutter build apk --release --dart-define=MASTER_PLAYER_API_URL=https://tu-dominio.example
```

## Estado y tareas pendientes

- [x] Pantalla para elegir servidor.
- [x] Pantalla de carga y conexión automática.
- [x] Rutas backend para catálogo y conexión Xtream.
- [x] Proxy inicial para reproducción de TV y películas.
- [ ] Desplegar el backend Next.js con soporte para rutas API y streaming.
- [ ] Configurar las tres variables privadas en el hosting.
- [ ] Configurar la variable pública `MASTER_PLAYER_API_URL` en GitHub Actions.
- [ ] Ejecutar compilaciones y probar la conexión real en Android, Android TV y Windows.
- [ ] Completar temporadas y episodios de series.

**Importante:** el código está preparado, pero la conexión real no se considera operativa hasta desplegar el backend, configurar sus variables y probarlo. El proveedor actual usa HTTP; solicita HTTPS al proveedor cuando esté disponible. El backend público de Master Player debe servirse siempre mediante HTTPS.

## Uso responsable

Añade únicamente contenido propio o para el que tengas derechos de distribución y reproducción.
