# App de Citas Médicas - Presentación del Proyecto

## 1. Descripción General del Proyecto

**Doctor Appointment App** es una aplicación móvil desarrollada con Flutter, diseñada para simplificar la gestión de citas médicas. El objetivo principal es ofrecer una plataforma intuitiva donde los pacientes puedan registrarse, iniciar sesión, gestionar su perfil y, a futuro, agendar citas con doctores.

Este documento detalla la arquitectura, las tecnologías y las funcionalidades clave implementadas, sirviendo como guía para la presentación del proyecto.

---

## 2. Pila Tecnológica

La aplicación se construyó utilizando un conjunto de tecnologías modernas y eficientes:

-   **Frontend**: Flutter y Dart para una interfaz de usuario nativa y de alto rendimiento en iOS y Android.
-   **Backend (BaaS)**: Firebase, una plataforma de Google que proporciona servicios esenciales:
    -   **Firebase Authentication**: Para gestionar el registro, inicio y cierre de sesión de usuarios.
    -   **Cloud Firestore**: Como base de datos NoSQL para almacenar y sincronizar los datos de la aplicación en tiempo real.

---

## 3. Arquitectura y Estructura

El proyecto sigue un principio de **separación de conceptos**, organizando el código en directorios específicos para mejorar la mantenibilidad y escalabilidad:

-   `lib/`: Directorio principal del código Dart.
    -   `auth/`: Contiene la lógica de autenticación, como el `AuthGate` que decide qué pantalla mostrar según el estado de la sesión.
    -   `login/`: Widgets y lógica para las pantallas de `Login` y `Register`.
    -   `screens/`: Pantallas principales de la aplicación, como `HomeScreen` y `ProfileScreen`.
    -   `profile/`: Widgets específicos para la página de perfil.
    -   `routes/`: Define el sistema de navegación y las rutas de la aplicación (`AppRouter`).
    -   `main.dart`: Punto de entrada de la aplicación, donde se inicializa Firebase y se configura `MaterialApp`.

---

## 4. Flujo de Autenticación

La autenticación es una característica central. El flujo se diseñó para ser seguro y ofrecer una experiencia de usuario fluida.

### a. Interfaz de Usuario (Login y Registro)

-   **Widgets Clave**:
    -   `Form` y `TextFormField`: Para crear formularios robustos que capturan las entradas del usuario (email, contraseña).
    -   `ElevatedButton`: Para disparar las acciones de inicio de sesión o registro.
    -   `SingleChildScrollView`: Para asegurar que la interfaz sea adaptable a diferentes tamaños de pantalla y evitar desbordamientos visuales.
-   **Importancia**: Estos widgets son la base para construir cualquier formulario en aplicaciones reales, permitiendo una captura de datos estructurada y validada.

### b. Validación de Formularios

-   **Implementación**: Se utiliza la propiedad `validator` de `TextFormField` para definir reglas de validación.
-   **Ejemplos**:
    -   **Campo obligatorio**: `if (value == null || value.isEmpty) { return 'Este campo es requerido'; }`
    -   **Formato de correo**: Se usa una expresión regular para asegurar que el texto ingresado sea un email válido.
    -   **Longitud de contraseña**: Se verifica que la contraseña cumpla con un mínimo de caracteres.

### c. Integración con Firebase Authentication

-   **Registro**: Se utiliza `FirebaseAuth.instance.createUserWithEmailAndPassword()` para crear un nuevo usuario.
-   **Inicio de Sesión**: Se invoca a `FirebaseAuth.instance.signInWithEmailAndPassword()` para autenticar a un usuario existente.
-   **Cierre de Sesión**: Una simple llamada a `FirebaseAuth.instance.signOut()` finaliza la sesión del usuario.

### d. Gestión del Estado de Sesión (AuthGate)

-   **Mecanismo**: El widget `AuthGate` utiliza un `StreamBuilder` que escucha el stream `FirebaseAuth.instance.authStateChanges()`.
-   **Funcionalidad**: Este stream emite un objeto `User` si el usuario está autenticado o `null` si no lo está. El `AuthGate` actúa como un "guardia", mostrando la pantalla de `LoginOrRegister` o el `MainLayout` (la app principal) según el estado de la sesión.

---

## 5. Navegación y Rutas

Una navegación bien definida es crucial para la estructura de la aplicación.

### a. Sistema de Rutas Centralizado

-   **Configuración**: En `main.dart`, `MaterialApp` se configura con `onGenerateRoute: AppRouter.onGenerateRoute`.
-   **`AppRouter`**: Esta clase centraliza la lógica de navegación. Un `switch` evalúa el nombre de la ruta solicitada y devuelve el `MaterialPageRoute` correspondiente. Esto hace que añadir o modificar rutas sea sencillo y evita la lógica de navegación dispersa por la aplicación.

### b. Flujo de Navegación Protegido

-   La combinación del `AuthGate` como ruta inicial y el `AppRouter` para las rutas internas crea un flujo de navegación seguro. Los usuarios no pueden acceder a las pantallas principales (como el perfil o el home) simplemente escribiendo su URL, ya que el `AuthGate` siempre validará primero su estado de autenticación.

---

## 6. Gestión de Datos

Firestore almacena y sincroniza los datos de la aplicación en tiempo real.

### a. Estructura de la Base de Datos

-   **Modelo NoSQL**: Firestore organiza los datos en **colecciones** de **documentos**.
-   **Colección `users`**: En este proyecto, se utiliza una colección `users`. Cada vez que un usuario se registra, se crea un nuevo documento en esta colección. El ID del documento corresponde al UID del usuario en Firebase Authentication.
-   **Ventajas**: Este modelo es flexible y permite almacenar datos dinámicos (como información de perfil, y en el futuro, citas) sin necesidad de un esquema rígido.

### b. Operaciones CRUD (Crear, Leer, Actualizar, Eliminar)

-   **Create**: Al registrarse un usuario, se crea un documento en la colección `users` con su email y otros datos iniciales.
-   **Read**: La pantalla de perfil (`ProfileScreen`) lee los datos del documento del usuario actual para mostrar su información.
-   **Update**: Se podría implementar fácilmente una función para que el usuario actualice su nombre, foto de perfil, etc.
-   **Delete**: Al eliminar un usuario, también se borraría su documento correspondiente en Firestore.

---
