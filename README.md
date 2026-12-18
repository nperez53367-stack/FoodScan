FoodScan - Escáner Nutricional InteligenteFoodScan es una aplicación móvil diseñada para empoderar a los consumidores mediante la transparencia alimentaria. Permite escanear códigos de barras en tiempo real para obtener información nutricional detallada, alertas visuales y llevar un historial de consumo.
Propuesta y Valor AgregadoLa falta de transparencia en el etiquetado nutricional dificulta tomar decisiones informadas al comprar alimentos. FoodScan resuelve esto transformando datos técnicos en información clara y visual: Escaneo Rápido: Lectura de códigos de barras en tiempo real desde la cámara. Información Clara y Visual: Desglose nutricional comprensible (Nutri-Score, macronutrientes, ingredientes). Historial de Productos: Almacenamiento local de productos escaneados para consultas rápidas offline. Modo Oscuro (Dark Mode): Interfaz adaptable para una mejor experiencia visual y ahorro de batería.Público ObjetivoPersonas preocupadas por su salud y alimentación.Usuarios con restricciones dietéticas o alergias alimentarias.Consumidores que desean conocer exactamente qué están consumiendo.
Arquitectura del ProyectoEl proyecto implementa una Arquitectura en Capas para garantizar un código limpio, escalable y fácil de mantener:
┌─────────────────────────────────────────────────────────────┐
│                    PRESENTACIÓN (VISTAS)                    │
├─────────────┬─────────────┬─────────────┬───────────────────┤
│  Splash     │   Login     │    Home     │     Scanner       │
│  Screen     │   Screen    │   Screen    │     Screen        │
├─────────────┴─────────────┴─────────────┴───────────────────┤
│                    WIDGETS REUTILIZABLES                    │
├─────────────────────────────────────────────────────────────┤
│                    SERVICIOS (LÓGICA)                       │
├───────────────────┬───────────────────┬─────────────────────┤
│  API Service      │  SharedPrefs      │  Historial          │
│  (Open Food Facts)│  Service          │  Service            │
├───────────────────┴───────────────────┴─────────────────────┤
│                    MODELOS (DATOS)                          │
└─────────────────────────────────────────────────────────────┘

Entra al directorio del proyecto:cd foodscan
Instala las dependencias:flutter pub get
Ejecuta la aplicación:flutter run
