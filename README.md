# Sensor Runner

Juego de reflejos para Android desarrollado con **Flutter** y **Dart**, en el que el jugador controla una bola usando los sensores del teléfono. El objetivo es recoger monedas, evitar rocas y avanzar de nivel sin perder todas las vidas.

- 🎬 **Video demostrativo:** [Ver demo en YouTube](https://youtube.com/shorts/m0atoR9Uf5M)
- 📦 **APK lista para probar:** [Descargar Sensor_runner](https://epnecuador-my.sharepoint.com/:f:/r/personal/ariel_arias01_epn_edu_ec/_layouts/15/onedrive.aspx?id=%2Fpersonal%2Fariel%5Farias01%5Fepn%5Fedu%5Fec%2FDocuments%2FSensor%5Frunner&share=cgpcneyxLyIASLQ53nkUm%2D%2DwEgUDYrP0d8naH1e9UhzwlceW6A)

---

## Tabla de contenidos

1. [Descripción y objetivo](#descripción-y-objetivo)
2. [Mecánica de juego](#mecánica-de-juego)
3. [Sensores utilizados](#sensores-utilizados)
4. [Arquitectura de la solución](#arquitectura-de-la-solución)
5. [Instalación y ejecución](#instalación-y-ejecución)
6. [Capturas de pantalla](#capturas-de-pantalla)
7. [Autor](#autor)

---

## Descripción y objetivo

Sensor Runner es un juego de un solo jugador en el que la bola se desplaza horizontalmente en la parte inferior de la pantalla. Los objetos caen desde la parte superior y el jugador debe interceptarlos o esquivarlos.

**Objetivo principal:** reunir **60 monedas** para ganar la partida.

**Objetivo secundario:** obtener la mayor puntuación posible y superar tu récord guardado.

---

## Mecánica de juego

| Elemento | Efecto |
|---|---|
| 🟡 Moneda | +10 puntos y +1 moneda para la victoria |
| 🔴 Roca | Quita 1 vida (si no hay escudo) |
| 🔵 Escudo | Protege de las rocas durante 5 segundos |

**Condiciones de victoria y derrota**

- **Victoria:** reunir 60 monedas.
- **Derrota:** perder las 3 vidas.

**Niveles y dificultad progresiva**

- Cada 10 monedas se sube de nivel.
- Al subir de nivel, el juego se pausa y aparece una pantalla que indica el nuevo nivel. El jugador pulsa **"Comenzar nivel X"** para continuar.
- Con cada nivel aumentan la velocidad de caída y la probabilidad de aparición de rocas.

**Puntuación**

- Cada moneda vale 10 puntos.
- Sobrevivir suma 2 puntos por segundo.

---

## Sensores utilizados

El juego usa los sensores de movimiento del dispositivo a través del paquete [`sensors_plus`](https://pub.dev/packages/sensors_plus). El jugador puede elegir uno de tres modos de control en el menú.

### 1. Acelerómetro / gravedad (modo "Gravedad")

Mide la aceleración en los tres ejes, incluida la gravedad. Cuando el teléfono está en reposo, el eje X registra la inclinación lateral.

- **Lectura:** `AccelerometerEvent.x`
- **Procesamiento:** se aplica un filtro paso bajo `accelX += (e.x - accelX) * 0.25` para suavizar el temblor de la mano. Después se normaliza entre -1 y 1 dividiendo por 4,9 m/s² (la mitad de la gravedad).
- **Uso:** la posición de la bola se acerca a un objetivo proporcional a la inclinación.

### 2. Giroscopio (modo "Giroscopio")

Mide la velocidad angular, es decir, qué tan rápido gira el teléfono alrededor de cada eje.

- **Lectura:** `GyroscopeEvent.y` en rad/s.
- **Procesamiento:** la velocidad de rotación genera una aceleración horizontal en la bola. Una fricción exponencial (`exp(-dt * 2.5)`) la frena, lo que da una sensación de inercia.
- **Uso:** girar el teléfono impulsa la bola en esa dirección.

### 3. Táctil (modo "Táctil")

No es un sensor físico, pero funciona como alternativa cuando el dispositivo no tiene sensores de movimiento o para pruebas en computadora. La bola sigue el dedo horizontalmente.

---

## Arquitectura de la solución

El proyecto separa la lógica, la interfaz y la lectura de sensores en archivos independientes.

```
lib/
├── main.dart               # Punto de entrada, orientación y tema
├── menu_page.dart          # Menú: selección de control y récord
├── game_page.dart          # Bucle del juego, HUD, menús y wakelock
├── game_state.dart         # Lógica: movimiento, colisiones, puntos, niveles
├── game_painter.dart       # Dibujo de la escena con CustomPainter
└── sensor_controller.dart  # Suscripción a acelerómetro y giroscopio
```

### Flujo general

```
SensorController ──► GamePage (Ticker, 60 fps) ──► GameState.update(dt)
                          │                              │
                          ▼                              ▼
                    Hud / Overlay ◄──── ChangeNotifier ──► GamePainter
```

### Responsabilidades

- **`sensor_controller.dart`**: escucha los sensores y guarda su último valor.
- **`game_state.dart`**: contiene toda la lógica del juego. Extiende `ChangeNotifier`, así que la interfaz se actualiza cuando cambia el estado.
- **`game_page.dart`**: usa un `Ticker` para calcular `dt` en cada cuadro, traduce la entrada del sensor a una posición y gestiona las pantallas de pausa, nivel nuevo, victoria y derrota.
- **`game_painter.dart`**: dibuja el fondo, los objetos y la bola con `CustomPainter`.
- **`menu_page.dart`**: permite elegir el control y muestra la mejor puntuación.

### Persistencia

El récord se guarda con `shared_preferences` al terminar cada partida.

### Otras decisiones técnicas

- **Pantalla siempre encendida:** `wakelock_plus` mantiene la pantalla activa mientras se juega y se desactiva al salir.
- **Pausa automática:** el juego se pausa cuando la app pasa a segundo plano (`didChangeAppLifecycleState`).
- **Vibración:** `HapticFeedback` responde al recoger monedas, al recibir daño y al subir de nivel.

---

## Instalación y ejecución

### Requisitos

- [Flutter SDK](https://docs.flutter.dev/get-started/install) con Dart 3.
- Android Studio o VS Code con la extensión de Flutter.
- Un dispositivo Android físico con sensores de movimiento. Los sensores no funcionan en el emulador.
- En el teléfono: **Opciones de desarrollador** y **Depuración USB** activadas.

### 1. Clonar el repositorio

```bash
git clone <URL_DEL_REPOSITORIO>
cd sensor_runner
```

### 2. Instalar dependencias

```bash
flutter pub get
```

Las dependencias principales son:

| Paquete | Uso |
|---|---|
| `sensors_plus` | Acelerómetro, gravedad y giroscopio |
| `shared_preferences` | Guardar el récord |
| `wakelock_plus` | Mantener la pantalla encendida durante el juego |

### 3. Ejecutar en modo desarrollo

Conecta el teléfono por USB y ejecuta:

```bash
flutter devices
flutter run
```

### 4. Generar la APK

```bash
flutter build apk --release
```

La APK se genera en:

```
build/app/outputs/flutter-apk/app-release.apk
```

### 5. Instalar la APK en el teléfono

- **Descarga directa (APK lista para probar):** descarga el instalador desde [Sensor_runner (OneDrive)](https://epnecuador-my.sharepoint.com/:f:/r/personal/ariel_arias01_epn_edu_ec/_layouts/15/onedrive.aspx?id=%2Fpersonal%2Fariel%5Farias01%5Fepn%5Fedu%5Fec%2FDocuments%2FSensor%5Frunner&share=cgpcneyxLyIASLQ53nkUm%2D%2DwEgUDYrP0d8naH1e9UhzwlceW6A), ábrelo en tu teléfono y permite "Instalar apps desconocidas" si el sistema lo solicita.
- **Por cable con ADB:**
  ```bash
  adb install -r build/app/outputs/flutter-apk/app-release.apk
  ```
- **Manual (compilación local):** copia el archivo al teléfono (cable, Drive o Telegram), ábrelo y permite "Instalar apps desconocidas" si el sistema lo pide.

### Solución de problemas de compilación

Si Gradle muestra errores de versión, revisa estos archivos:

- `android/gradle/wrapper/gradle-wrapper.properties`: Gradle 9.5.0 o superior.
- `android/settings.gradle.kts`: plugin `com.android.application` en 9.1.1 o superior.

---

## Capturas de pantalla

>  **Video demostrativo:** [Ver juego en funcionamiento en YouTube](https://youtube.com/shorts/m0atoR9Uf5M)

<div align="center">

| Menú | Partida | Nivel nuevo | Fin de partida |
|:---:|:---:|:---:|:---:|
| <img src="docs/screenshots/framed/menu.png" alt="Menú principal" width="190" /> | <img src="docs/screenshots/framed/juego.png" alt="Partida en curso" width="190" /> | <img src="docs/screenshots/framed/nivel.png" alt="Pantalla de nuevo nivel" width="190" /> | <img src="docs/screenshots/framed/fin.png" alt="Pantalla de fin de partida" width="190" /> |

</div>

---

## Autor

**Nombre:** *(Ariel Alexander Arias Toasa)*
**Materia:** Flutter / Desarrollo de aplicaciones móviles
**Institución:** *(Escuela Politecnica Nacional)*