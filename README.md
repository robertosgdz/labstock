# Labstock

App móvil para llevar el inventario de un laboratorio desde el teléfono: escaneas el código de barras de un artículo, ajustas su stock y la app avisa de lo que se está acabando. El inventario se exporta a Excel con un botón.

La desarrollé a medida para un laboratorio. Funciona sin conexión: los datos se guardan en el propio teléfono.

![Panel de alertas, inventario, edición de un artículo y exportación a Excel](docs/capturas.png)

*Los artículos de las capturas son de ejemplo.*

**Tecnologías:** Flutter, Dart, SQLite (sqflite), Provider (MVVM), mobile_scanner, excel, share_plus y GitHub Actions.

## Qué hace

1. **Panel de inicio.** Cuántos artículos hay en cada categoría (neveras, envases y varios) y cuáles necesitan reponerse.
2. **Escanear.** Con la cámara lees el código de barras: si el artículo existe se abre para editarlo; si no, se crea con el código ya puesto.
3. **Ajustar el stock.** Botones + y − en cada artículo. El estado se recalcula solo:
   - **OK**, si hay al menos el mínimo recomendado.
   - **BAJO MÍNIMO**, si hay menos.
   - **SIN STOCK**, si no queda ninguno.
4. **Buscar y filtrar.** Por nombre, referencia o código de barras, y por categoría.
5. **Exportar a Excel.** Genera un `.xlsx` con todo el inventario y abre el menú de compartir del teléfono para enviarlo por correo, WhatsApp, Drive…

## Cómo funciona

```mermaid
flowchart LR
    V[Pantallas] --> VM[ViewModels con Provider]
    VM --> R[(SQLite en el teléfono)]
    VM --> E[Exportador de Excel]
    E --> C[Menú de compartir]
    S[Escáner de la cámara] --> VM
```

- **MVVM.** Las pantallas solo muestran datos; la lógica está en los ViewModels y el acceso a la base de datos en un repositorio.
- **Una sola regla de stock.** El estado de cada artículo se calcula en el modelo, y lo usan igual los botones + y − y el formulario.
- **Migraciones.** La base de datos lleva versión: al actualizar la app, las instalaciones antiguas añaden las columnas nuevas sin perder artículos.
- **Inspector solo en desarrollo.** Mientras se desarrolla, la base de datos se puede ver desde el navegador; en la versión instalada ese acceso está cerrado.

## Instalación

Necesitas el [SDK de Flutter](https://docs.flutter.dev/get-started/install) y un móvil Android (o el emulador de Android Studio).

```powershell
git clone https://github.com/robertosgdz/labstock.git
cd labstock
flutter pub get
flutter run
```

Para generar el APK e instalarlo en un móvil:

```powershell
flutter build apk --release
```

El archivo queda en `build/app/outputs/flutter-apk/app-release.apk`.

## Tests

```powershell
flutter test
```

24 tests comprueban las reglas de stock, la validación del número de pedido, la base de datos (también la actualización desde una versión antigua), los contadores del panel y el contenido del Excel exportado. GitHub Actions los ejecuta en cada cambio, junto con el análisis del código y la compilación del APK.

## Estructura

| Carpeta | Contenido |
|---|---|
| `lib/models` | Artículo y reglas de stock |
| `lib/repositories` | Base de datos SQLite |
| `lib/viewmodels` | Inventario e historial de exportaciones |
| `lib/services` | Generación del Excel |
| `lib/views` | Pantallas: inicio, inventario, detalle, escáner y exportación |
| `lib/widgets` | Tarjetas y campos reutilizables |
| `test` | Tests |

## Limitaciones

- Cada teléfono tiene su propio inventario: no se sincroniza entre dispositivos ni con un servidor. La forma de sacar los datos es el Excel.
- Los artículos se crean y se editan, pero no se pueden borrar desde la app.
- Está probada en Android. La versión de iPhone compila en GitHub Actions, pero no la he probado en un dispositivo.
