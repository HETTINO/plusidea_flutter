# Plusidea

Aplicación Android hecha con **Flutter y Dart** que permite a los creadores de contenido organizar y centralizar la información de cada grabación: empresa que contrata, locación, guion, materiales, outfit, enlace de inspiración y pago acordado.

La app autentica usuarios y gestiona sus datos en un **servicio remoto** (Supabase), aplicando **MVVM y Clean Architecture**. No guarda datos de negocio en el dispositivo.

## Funcionalidades

- Registro e inicio de sesión reales con JWT, cierre de sesión y restauración de la sesión al abrir la app.
- Consulta y creación de **empresas** y **locaciones** (entidades maestras).
- Registro, consulta, **edición y eliminación** de **proyectos** (entidad transaccional relacionada con una empresa y una locación). Eliminar pide confirmación.
- Lista de proyectos con buscador y filtro por tipo de contenido (Reel, Video largo, Foto/Post, Historia, Unboxing).
- Detalle de cada proyecto.
- Validaciones: no se aceptan fechas ni horas pasadas y el pago acordado debe ser mayor a 0.
- Estados de carga, datos, vacío y error, con botón **Reintentar** ante fallos de red.
- Tema claro u oscuro, guardado en el dispositivo.

## Tecnologías

| Necesidad | Herramienta |
|---|---|
| Estado e inyección de dependencias | `provider` con `ChangeNotifier` |
| Navegación y rutas protegidas | `go_router` |
| Conexión con el servicio remoto | `dio` |
| Tokens de sesión | `flutter_secure_storage` |
| Preferencias (tema) | `shared_preferences` |
| Servicio remoto | Supabase (Auth y API REST sobre PostgreSQL) |
| Versionado | Git y GitHub |

## Arquitectura

Cada flujo sigue la misma cadena, y ninguna capa se salta a otra:

```
Pantalla  ->  ViewModel  ->  Repository (abstracto)  ->  ApiService (dio)  ->  Supabase
```

- **Presentación** (`presentation`): pantallas y ViewModels. La pantalla solo dibuja y llama métodos del ViewModel; el ViewModel guarda el estado y avisa con `notifyListeners()`. Nunca hacen solicitudes remotas directas.
- **Dominio** (`domain`): entidades, contratos de los repositorios (clases abstractas) y casos de uso. Los casos de uso `CrearProyecto` y `ActualizarProyecto` concentran las reglas de negocio (en `reglas_proyecto.dart`): validan el proyecto y, si el usuario escribió una empresa o locación nueva, la crean antes de guardarlo.
- **Datos** (`data`): implementaciones de los repositorios. Usan `ApiService`, el único lugar donde se crea `Dio`.
- **Dependencias**: se entregan con `Provider` desde `main.dart`. Los ViewModels reciben los repositorios por el constructor.

### Estructura de carpetas

```
lib/
├── main.dart                  Dependencias con MultiProvider
├── core/
│   ├── config/                URL y clave del servicio (por --dart-define)
│   ├── errors/                AppException
│   ├── network/               ApiService (dio, token y renovación de sesión)
│   ├── storage/               SessionStorage (flutter_secure_storage)
│   ├── router/                go_router, rutas protegidas y barra inferior
│   ├── state/                 ViewState (cargando, datos, vacío, error)
│   ├── theme/                 Tema y preferencia de tema oscuro
│   ├── utils/                 Formatos y validadores
│   └── widgets/               Componentes reutilizables
└── features/
    ├── auth/                  Registro, inicio de sesión y sesión
    ├── empresas/              Entidad maestra
    ├── locaciones/            Entidad maestra
    ├── proyectos/             Entidad transaccional, formulario y detalle
    └── ajustes/               Tema y cierre de sesión
```

Dentro de cada funcionalidad: `domain/` (entidades, repositorios, casos de uso), `data/` (implementaciones) y `presentation/` (ViewModels y pantallas).

### Rutas

| Ruta | Pantalla | Acceso |
|---|---|---|
| `/splash` | Bienvenida y restauración de sesión | Pública |
| `/login`, `/registro` | Inicio de sesión y registro | Pública |
| `/proyectos`, `/empresas`, `/locaciones`, `/ajustes` | Pestañas principales | Con sesión |
| `/proyectos/nuevo` | Formulario de proyecto | Con sesión |
| `/proyectos/:id` | Detalle de un proyecto (ruta con parámetro) | Con sesión |
| `/proyectos/:id/editar` | Edición de un proyecto | Con sesión |

El `redirect` de `go_router` escucha el estado de la sesión: sin sesión solo se puede entrar a `/login` y `/registro`.

## Seguridad

- Los **tokens JWT** se guardan con `flutter_secure_storage`, nunca en `shared_preferences`. Si el token vence, `ApiService` lo renueva con el refresh token; si no se puede renovar, la app vuelve al login.
- Cada fila de la base de datos pertenece a un usuario y la **seguridad por fila (RLS)** de Supabase hace que cada usuario solo vea y modifique lo suyo. El acceso anónimo está bloqueado.
- Las claves **no están en el repositorio**: se pasan al compilar con `--dart-define`.

## Cómo configurar y ejecutar

### Requisitos

- Flutter con Dart 3.13.7 o superior (`flutter --version`).
- Un teléfono Android con depuración USB o un emulador.
- Una cuenta de Supabase.

### 1. Servicio remoto (Supabase)

1. Crear un proyecto en [supabase.com](https://supabase.com).
2. En **SQL Editor**, ejecutar el archivo [`docs/supabase_schema.sql`](docs/supabase_schema.sql). Crea las tres tablas, sus relaciones, validaciones y la seguridad por usuario.
3. Copiar la **Project URL** y la **publishable key** (*Project Settings, API*). No usar nunca la clave `service_role`.

Por defecto Supabase exige **confirmar el correo** al registrarse: tras crear la cuenta hay que abrir el enlace del mensaje antes de iniciar sesión.

### 2. Ejecutar la app

```bash
git clone https://github.com/HETTINO/plusidea_flutter.git
cd plusidea_flutter
flutter pub get
flutter run -d <id-del-dispositivo> \
  --dart-define=SUPABASE_URL=https://TU-PROYECTO.supabase.co \
  --dart-define=SUPABASE_KEY=TU-CLAVE-PUBLICABLE
```

El identificador del dispositivo se ve con `flutter devices`. En VS Code se puede guardar esa configuración en `.vscode/launch.json` con la lista `args` (ese archivo está en `.gitignore`).

### 3. Generar el APK

```bash
flutter build apk --release \
  --dart-define=SUPABASE_URL=https://TU-PROYECTO.supabase.co \
  --dart-define=SUPABASE_KEY=TU-CLAVE-PUBLICABLE
```

El archivo queda en `build/app/outputs/flutter-apk/app-release.apk`. Si se compila sin las dos claves, la app no podrá conectarse.

### 4. Pruebas

```bash
flutter test
```

## Decisiones de diseño

- **`dio` con la API REST de Supabase en lugar de su SDK.** Así se cumple el uso de `ApiService` con `dio` y los tokens quedan en `flutter_secure_storage`. El SDK oficial de Supabase guarda la sesión por su cuenta y no permite elegir ese almacenamiento con la misma facilidad.
- **Sin datos de negocio en el dispositivo.** Toda lista se consulta al servicio remoto; después de crear un proyecto, la lista se vuelve a consultar y no se agrega a mano.
- **Alcance de las operaciones.** Los proyectos (la entidad transaccional) tienen el ciclo completo: crear, consultar, editar y eliminar. Las empresas y locaciones (maestras) se consultan y se crean, también desde el formulario del proyecto. No se implementó editarlas ni eliminarlas: la base de datos impide borrar una empresa o locación que ya tiene proyectos, y se dejó como trabajo futuro para concentrar el esfuerzo en autenticación, arquitectura y manejo de errores.
- **Edición de proyectos pasados.** Al editar, la fecha y la hora solo se revisan si el usuario las cambia; así se puede corregir otro dato de una grabación que ya ocurrió.
- **Dos casos de uso** (`CrearProyecto` y `ActualizarProyecto`), porque solo ahí hay reglas de negocio que los justifican. Consultar y eliminar son llamadas directas al repositorio, sin lógica adicional.

## Equipo

| Integrante | Responsabilidad principal |
|---|---|
| Cristina Cedeño | Servicio remoto en Supabase (tablas y seguridad), `ApiService`, sesión segura, repositorios, casos de uso y reglas de negocio |
| Shirley | Interfaz, ViewModels con `ChangeNotifier`, navegación con `go_router` y estados de la pantalla |
