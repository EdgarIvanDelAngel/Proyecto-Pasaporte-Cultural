# Pasaporte Cultural — Proyecto Ampliado

Aplicación Flutter independiente para descubrir espacios culturales (museos, galerías y centros culturales), gestionar favoritos, registrar visitas mediante código único, consultar el pasaporte personal, seguir el progreso de retos y administrar catálogo/retos según el perfil del usuario.

Ubicación del proyecto:
`Desarrollo Movil/Desarrollo Movil Tareas/Proyecto ampliado - Pasaporte Cultural`

---

## 1. Decisiones Técnicas y Arquitectura

- **Framework y Lenguaje**: Flutter 3.47.9 + Dart 3.13.7 (Material 3).
- **Gestión de Estado, Rutas y Guardas**: `get` (`GetMaterialApp`, `GetxController`, `Obx`, `Bindings`, `GetMiddleware`) organizado en **arquitectura modular por característica** (`lib/modules/`).
- **Persistencia Real Local**: `hive` + `hive_flutter` inicializado con `Hive.initFlutter('pasaporte_cultural_db')`.
  - Las entidades y la sesión activa se almacenan en cajas persistentes (`pc_users`, `pc_places`, `pc_visits`, `pc_favorites`, `pc_challenges`, `pc_session`, `pc_meta`).
  - La carga inicial (`DemoSeedFactory`) es idempotente: solo siembra la primera vez y **nunca sobrescribe** favoritos, visitas ni cambios del editor entre ejecuciones.
- **Criterio de día y zona horaria (Regla 3 y Regla 6)**: Todas las comparaciones de día calendario (límite de 1 visita por lugar/día y rango inclusivo de retos `[fechaInicio, fechaFin]`) se evalúan en **fecha calendario local** del dispositivo (`DateTime.toLocal()` normalizada a `YYYY-MM-DD`) a través de `lib/core/date_helper.dart`.
- **Autorización en doble capa (Regla 9)**:
  1. Navegación protegida mediante `GuestMiddleware`, `SessionMiddleware` y `EditorRoleMiddleware` (`lib/middlewares/access_middlewares.dart`).
  2. Validación obligatoria de rol en escritura dentro de `AuthorizationService`, invocada en `PlaceService` y `ChallengeService`.

### Estructura de Carpetas

```text
lib/
├── main.dart
├── core/               # Constantes, categorías, fechas, validadores, tema, errores y contenedor de dependencias
├── data/
│   ├── models/         # UserModel, PlaceModel, VisitModel, FavoriteModel, ChallengeModel
│   ├── providers/      # LocalStorageProvider (Hive.initFlutter / cajas persistentes)
│   ├── repositories/   # User, Place, Visit, Favorite, Challenge y Session Repositories
│   ├── services/       # Session, Authorization, Place, Favorite, Checkin, Visit y Challenge Services
│   └── factories/      # DemoSeedFactory (12 lugares, 4 retos, 2 usuarios demo)
├── middlewares/        # GuestMiddleware, SessionMiddleware, EditorRoleMiddleware
├── routes/             # AppRoutes y AppPages
├── widgets/            # EmptyStateView, CategoryBadge, StatusBadge, PlaceArtworkHeader, ChallengeProgressCard
└── modules/            # access, home, places, favorites, checkin, passport, challenges, profile, admin
test/                   # Equivalente Flutter de `tests/` (reglas de negocio, persistencia real y recorrido UI)
```

---

## 2. Datos de Demostración y Acceso

### Perfiles de Prueba (Acceso Rápido o por Correo)

| Perfil | Nombre | Correo de acceso | Permisos |
| :--- | :--- | :--- | :--- |
| **Visitante** | Elena Sofía Morales | `visitante@pasaporte.cultura` | Explorar catálogo, favoritos, registrar visitas, consultar pasaporte, retos y perfil. |
| **Editor** | Dr. Martín Rivera | `editor@pasaporte.cultura` | Todo lo anterior + módulo **Administración** (crear, editar y desactivar lugares; crear y editar retos). |

### Códigos de Registro Válidos (12 Lugares Semilla)

| Categoría | Lugar | Municipio | Código válido |
| :--- | :--- | :--- | :--- |
| Museo | Museo de Historia y Memoria | Centro | `MUS-001` |
| Museo | Museo Nacional de Arte Moderno | Chapultepec | `MUS-002` |
| Museo | Museo Casa de los Cronistas | Coyoacán | `MUS-003` |
| Museo | Museo de Arte Popular Regional | San Ángel | `MUS-004` |
| Galería | Galería Luz del Sur | Coyoacán | `GAL-001` |
| Galería | Galería Trazo Urbano | Centro | `GAL-002` |
| Galería | Galería Jardín de Esculturas | San Ángel | `GAL-003` |
| Galería | Galería Mirador Fotográfico | Chapultepec | `GAL-004` |
| Centro cultural | Centro Cultural El Claustro | Centro | `CEN-001` |
| Centro cultural | Centro Cultural Casa del Árbol | Coyoacán | `CEN-002` |
| Centro cultural | Centro Cultural Estación del Bosque | Chapultepec | `CEN-003` |
| Centro cultural | Centro Cultural Patio de San Ángel | San Ángel | `CEN-004` |

### Retos Semilla (4 Retos: 3 Activos + 1 Finalizado)
1. **Ruta de los Museos** (`museo`, meta: 3, activo durante el año actual).
2. **Miradas en Galería** (`galeria`, meta: 2, activo durante el año actual).
3. **Vida en Centros Culturales** (`centro_cultural`, meta: 2, activo durante el año actual).
4. **Edición Especial: Museos del Año Anterior** (`museo`, meta: 2, finalizado histórico).

---

## 3. Instalación, Ejecución y Pruebas

Desde la carpeta `Proyecto ampliado - Pasaporte Cultural`:

```bash
flutter pub get
dart format lib test
flutter analyze
flutter test
```

### Ejecución por plataforma
```bash
# Web (Chrome)
flutter run -d chrome

# Windows Desktop
flutter run -d windows

# Android (emulador o dispositivo conectado)
flutter run -d android
```
