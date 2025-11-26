# Nova App Player - YouTube App Replica

Una aplicación iOS moderna que replica la experiencia de YouTube, con soporte para reproducción de videos nativa dentro de la app.

## 📱 Características

- **Reproductor de Video Nativo**: Reproducción de videos usando AVPlayer nativo de iOS
- **Extracción de Streams**: Servicio inteligente para extraer streams de video de YouTube
- **Fallback Automático**: Si el stream nativo no está disponible, usa WKWebView como respaldo
- **Búsqueda de Videos**: Búsqueda integrada usando la API de YouTube
- **Videos Trending**: Visualiza los videos más populares
- **Interfaz Moderna**: UI inspirada en YouTube con SwiftUI

## 🎬 Vista Previa

![App Preview](assets/app-preview.png)

## 🏗️ Arquitectura

El proyecto está organizado siguiendo una arquitectura MVVM:

```
YoutubeAppReplica/
├── Components/          # Componentes reutilizables
├── Models/             # Modelos de datos
├── Services/           # Servicios de API y lógica de negocio
├── Utils/              # Utilidades y constantes
├── ViewModels/         # ViewModels para la lógica de presentación
└── Views/              # Vistas SwiftUI
```

## 🔧 Tecnologías Utilizadas

- **SwiftUI**: Framework de UI declarativa
- **AVKit**: Reproductor de video nativo
- **WebKit**: Fallback para reproducción web
- **Combine**: Programación reactiva
- **YouTube Data API v3**: Para obtener información de videos

## 🚀 Requisitos

- iOS 15.0+
- Xcode 14.0+
- Swift 5.7+
- API Key de YouTube Data API v3

## 📦 Instalación

1. Clona el repositorio:
```bash
git clone https://github.com/ErickAntoni0/Nova-App-Player.git
cd Nova-App-Player
```

2. Abre el proyecto en Xcode:
```bash
open YoutubeAppReplica.xcodeproj
```

3. Configura tu API Key de YouTube:
   - Obtén una API Key desde [Google Cloud Console](https://console.cloud.google.com/)
   - Agrega la API Key en `EnvironmentKeys.swift` o configúrala como variable de entorno

4. Compila y ejecuta el proyecto en Xcode

## 🔑 Configuración de API Key

Para usar la aplicación, necesitas una API Key de YouTube Data API v3:

1. Ve a [Google Cloud Console](https://console.cloud.google.com/)
2. Crea un nuevo proyecto o selecciona uno existente
3. Habilita la YouTube Data API v3
4. Crea credenciales (API Key)
5. Configura la API Key en el proyecto

## 📂 Estructura del Proyecto

### Servicios Principales

- **YouTubeStreamService**: Extrae streams de video de YouTube para reproducción nativa
- **YoutubeAPIService**: Maneja las llamadas a la API de YouTube
- **YoutubeHomeService**: Obtiene videos trending y populares
- **NetworkManager**: Gestión de red y peticiones HTTP

### Vistas Principales

- **HomeView**: Pantalla principal con videos trending
- **SearchView**: Búsqueda de videos
- **VideoDetailView**: Detalles y reproducción de video
- **VideoPlayerView**: Reproductor de video con soporte nativo y fallback

## 🎯 Funcionalidades del Reproductor

El reproductor implementa un sistema inteligente de dos niveles:

1. **Nivel 1 - Reproductor Nativo (AVPlayer)**:
   - Intenta extraer el stream directo del video
   - Reproducción nativa con controles de iOS
   - Mejor rendimiento y experiencia de usuario

2. **Nivel 2 - Fallback (WKWebView)**:
   - Si la extracción falla, usa el reproductor embebido de YouTube
   - Garantiza que siempre haya una opción de reproducción

## 🤝 Contribuciones

Las contribuciones son bienvenidas. Por favor:

1. Fork el proyecto
2. Crea una rama para tu feature (`git checkout -b feature/AmazingFeature`)
3. Commit tus cambios (`git commit -m 'Add some AmazingFeature'`)
4. Push a la rama (`git push origin feature/AmazingFeature`)
5. Abre un Pull Request

## 📝 Licencia

Este proyecto es de código abierto y está disponible bajo la [MIT License](LICENSE).

## 👨‍💻 Autor

**Erick Jair Muciño Antonio**

- GitHub: [@ErickAntoni0](https://github.com/ErickAntoni0)

## 🙏 Agradecimientos

- YouTube por la API de datos
- La comunidad de SwiftUI y iOS

## ⚠️ Nota Legal

Esta aplicación es una réplica educativa de YouTube. Asegúrate de cumplir con los términos de servicio de YouTube y las políticas de uso de su API.

---

⭐ Si te gusta este proyecto, ¡dale una estrella!

