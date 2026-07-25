# Reporte Express

Aplicación móvil desarrollada en Flutter para la gestión de Mantenimiento y Soporte Técnico. 

## Objetivos
- Proveer una interfaz rápida y sencilla para que cualquier usuario pueda reportar incidencias dentro de unas instalaciones o edificio.
- Estandarizar la recolección de datos, asegurando que cada reporte cuente con categoría de falla, descripción, ubicación precisa y coordenadas GPS.
- Minimizar el tiempo de atención al notificar instantáneamente a una central o número de soporte específico.

## Alcances
- **Categorización:** Soporta distintos tipos de incidentes como Fallas Eléctricas, Fugas de Agua, problemas de Red/Internet, daños a Mobiliario, entre otros.
- **Geolocalización:** Integra servicios de ubicación para adjuntar coordenadas exactas del origen del reporte.
- **Configuración Dinámica:** Cuenta con un panel de ajustes protegido por PIN para que los administradores definan el número de celular receptor y configuren los permisos de hardware.
- **Temas:** Ofrece una interfaz de usuario estética y fluida, personalizable con modos claro, oscuro y la preferencia del sistema.

## Funcionamiento Offline
Una de las características más fuertes de **Reporte Express** es su capacidad para operar completamente **fuera de línea (offline)**:
- **Ausencia de Internet:** La aplicación no depende de conexiones Wi-Fi o datos móviles convencionales (REST APIs, Firebase, etc.) para transmitir la incidencia.
- **Transmisión por Hardware SMS:** Todos los reportes se procesan, empaquetan y envían directamente a través de un mensaje de texto (SMS) utilizando la red celular tradicional. Esto garantiza que el reporte llegue a la central de mantenimiento siempre que haya cobertura celular básica (GSM/3G/4G/5G), incluso si los servicios de internet se han caído (por ejemplo, durante una "Falla Eléctrica" o caída de "Red / Internet").
- **GPS local:** La obtención de coordenadas puede aprovechar los sensores GPS nativos del dispositivo que no forzosamente requieren conexión a internet activa para triangular la posición, dependiendo de las capacidades del hardware del teléfono.
