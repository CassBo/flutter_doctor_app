# doctor_appointment_app

Un proyecto de Flutter que implementa un sistema completo de autenticación de usuarios (registro, inicio de sesión y sesión de invitado) utilizando **Firebase Authentication**.

## Getting Started

This project is a starting point for a Flutter application.

A few resources to get you started if this is your first Flutter project:

- [Lab: Write your first Flutter app](https://docs.flutter.dev/get-started/codelab)
- [Cookbook: Useful Flutter samples](https://docs.flutter.dev/cookbook)

For help getting started with Flutter development, view the
[online documentation](https://docs.flutter.dev/), which offers tutorials,
samples, guidance on mobile development, and a full API reference.

---

## ⚙️ Configuración de Firebase

La integración con Firebase es el núcleo de la autenticación de esta aplicación. La configuración se realiza en los siguientes pasos:

### 1. Inicialización en `main.dart`

Antes de que la aplicación se ejecute, es crucial inicializar Firebase. Esto se hace en la función `main()` de manera asíncrona.

- `WidgetsFlutterBinding.ensureInitialized()`: Garantiza que el motor de Flutter esté listo.
- `Firebase.initializeApp()`: Conecta la app con tu proyecto de Firebase usando las credenciales específicas de la plataforma (Android, iOS, Web).

```dart
// C:/Users/cassi/IdeaProjects/doctor_appointment_app/lib/main.dart

void main() async {
  // Asegura que los bindings de Flutter estén inicializados.
  WidgetsFlutterBinding.ensureInitialized();
  // Inicializa Firebase para la plataforma actual.
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  runApp(const MyApp());
}
```

### 2. Opciones de Configuración (`firebase_options.dart`)

Este archivo, generado automáticamente por la herramienta `FlutterFire CLI`, contiene todas las claves de API y configuraciones necesarias para cada plataforma (web, android, ios, etc.). Es la forma en que `Firebase.initializeApp` sabe a qué proyecto conectarse.

```dart
// C:/Users/cassi/IdeaProjects/doctor_appointment_app/lib/firebase_options.dart

class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    // ... lógica para devolver la configuración correcta
  }

  static const FirebaseOptions web = FirebaseOptions(...);
  static const FirebaseOptions android = FirebaseOptions(...);
  static const FirebaseOptions ios = FirebaseOptions(...);
  // ... y otras plataformas
}
```

### 3. Dependencias en `pubspec.yaml`

Para que todo esto funcione, se agregaron los siguientes paquetes de Firebase:

```yaml
# C:/Users/cassi/IdeaProjects/doctor_appointment_app/pubspec.yaml

dependencies:
  flutter:
    sdk: flutter
  # ... otras dependencias
  firebase_core: ^2.32.0 # Paquete principal para la funcionalidad de Firebase
  firebase_auth: ^4.20.0 # Paquete para los servicios de autenticación
```

---

## 🔐 Flujo de Autenticación

El flujo de la aplicación está diseñado para reaccionar al estado de autenticación del usuario en tiempo real.

### 1. `AuthGate` - La Puerta de Entrada

`auth/auth_gate.dart` actúa como el controlador principal de la navegación inicial. Utiliza un `StreamBuilder` para escuchar los cambios en el estado de autenticación del usuario.

- **Stream**: `FirebaseAuth.instance.authStateChanges()` emite un nuevo valor (`User` o `null`) cada vez que un usuario inicia o cierra sesión.
- **Lógica**:
  - Si el `snapshot` del stream contiene datos (`snapshot.hasData`), significa que hay un usuario activo, y se muestra la `HomeScreen`.
  - Si no, el usuario es dirigido a `LoginOrRegister` para que inicie sesión o se registre.

```dart
// C:/Users/cassi/IdeaProjects/doctor_appointment_app/lib/auth/auth_gate.dart

class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: StreamBuilder<User?>(
        stream: FirebaseAuth.instance.authStateChanges(),
        builder: (context, snapshot) {
          // Si el usuario está autenticado
          if (snapshot.hasData) {
            return const HomeScreen();
          }
          // Si el usuario no está autenticado
          return const LoginOrRegister();
        },
      ),
    );
  }
}
```

### 2. `LoginOrRegister` - El Intercambiador de Páginas

`auth/login_or_register.dart` es un widget simple con estado que decide si mostrar la pantalla de `LoginScreen` o `RegisterScreen`.

- Mantiene un booleano `showLoginPage`.
- La función `togglePages()` invierte el valor de ese booleano, causando que la UI se reconstruya para mostrar la otra pantalla.
- Esta función se pasa como un callback a las pantallas de login y registro para que puedan controlarlo.

```dart
// C:/Users/cassi/IdeaProjects/doctor_appointment_app/lib/auth/login_or_register.dart

class _LoginOrRegisterState extends State<LoginOrRegister> {
  bool showLoginPage = true;

  void togglePages() {
    setState(() {
      showLoginPage = !showLoginPage;
    });
  }

  @override
  Widget build(BuildContext context) {
    return showLoginPage 
        ? LoginScreen(showRegisterPage: togglePages) 
        : RegisterScreen(showLoginPage: togglePages);
  }
}
```

### 3. `LoginScreen` - Inicio de Sesión

`login/login_screen.dart` contiene la UI y la lógica para que el usuario acceda.

- **Controladores**: Usa `TextEditingController` para capturar el email y la contraseña.
- **Estado de Carga**: Un booleano `_isLoading` se usa para deshabilitar el botón de inicio de sesión y mostrar un `CircularProgressIndicator` mientras se procesa la solicitud, mejorando la experiencia de usuario.
- **Lógica de Inicio de Sesión (`_signInWithEmailAndPassword`)**:
  - Llama a `_auth.signInWithEmailAndPassword`.
  - Utiliza un bloque `try-catch` para manejar `FirebaseAuthException`. Se muestran mensajes de error específicos y amigables al usuario (ej. "Contraseña incorrecta", "Usuario no encontrado") usando un `SnackBar`.
  - El bloque `finally` asegura que `_isLoading` se restablezca a `false` tanto si la operación tiene éxito como si falla.
- **Inicio Anónimo (`_signInAnonymously`)**: Llama a `_auth.signInAnonymously()` para crear una sesión de invitado temporal.

```dart
// C:/Users/cassi/IdeaProjects/doctor_appointment_app/lib/login/login_screen.dart

Future<void> _signInWithEmailAndPassword() async {
  // ... validación de campos vacíos
  setState(() => _isLoading = true);

  try {
    await _auth.signInWithEmailAndPassword(
      email: _emailController.text.trim(),
      password: _passwordController.text.trim(),
    );
    // La navegación es manejada por AuthGate
  } on FirebaseAuthException catch (e) {
    String message;
    switch (e.code) {
      case 'user-not-found': message = 'No se encontró un usuario con ese correo.'; break;
      case 'wrong-password': message = 'La contraseña es incorrecta.'; break;
      default: message = 'Ocurrió un error. Inténtalo de nuevo.';
    }
    _showErrorSnackbar(message);
  } finally {
    if (mounted) {
      setState(() => _isLoading = false);
    }
  }
}
```

### 4. `RegisterScreen` - Creación de Cuenta

`login/register_screen.dart` permite a los nuevos usuarios crear una cuenta.

- **Validación**: Antes de llamar a Firebase, comprueba si las contraseñas introducidas coinciden.
- **Lógica de Registro (`_signUp`)**:
  - Llama a `_auth.createUserWithEmailAndPassword`.
  - Al igual que en el login, maneja `FirebaseAuthException` para errores comunes como `email-already-in-use` o `weak-password`.
  - Si el registro es exitoso, `AuthGate` detectará automáticamente el nuevo estado de autenticación y redirigirá al usuario a `HomeScreen`.

```dart
// C:/Users/cassi/IdeaProjects/doctor_appointment_app/lib/login/register_screen.dart

Future<void> _signUp() async {
  if (_passwordController.text.trim() != _confirmPasswordController.text.trim()) {
    _showErrorSnackbar("Las contraseñas no coinciden.");
    return;
  }

  setState(() => _isLoading = true);

  try {
    await _auth.createUserWithEmailAndPassword(
      email: _emailController.text.trim(),
      password: _passwordController.text.trim(),
    );
    // La navegación se manejará automáticamente por el AuthGate
  } on FirebaseAuthException catch (e) {
    // ... manejo de errores similar al login
  } finally {
    if (mounted) {
      setState(() => _isLoading = false);
    }
  }
}
```

### 5. `HomeScreen` - Pantalla Principal

`home_screen.dart` es la pantalla a la que llega el usuario tras autenticarse.

- **Datos del Usuario**: Obtiene la información del usuario actual a través de `FirebaseAuth.instance.currentUser`. Muestra el email del usuario o "Invitado" si la sesión es anónima.
- **Cerrar Sesión**: Un `IconButton` en la `AppBar` llama a `FirebaseAuth.instance.signOut()`. Esta acción provoca que el stream de `AuthGate` emita un valor `null`, redirigiendo al usuario de vuelta a la pantalla de login.

```dart
// C:/Users/cassi/IdeaProjects/doctor_appointment_app/lib/home_screen.dart

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Página Principal'),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () => FirebaseAuth.instance.signOut(),
          ),
        ],
      ),
      body: Center(
        child: Text('¡Bienvenido!\nHas iniciado sesión como:\n${user?.email ?? 'Invitado'}'),
      ),
    );
  }
}
```
