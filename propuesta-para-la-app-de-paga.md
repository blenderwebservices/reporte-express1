# Propuesta de Implementación y Esquema de Base de Datos (App de Paga)

A partir de los requerimientos establecidos en `Readme-v2.md`, la siguiente es una propuesta de arquitectura y esquema de base de datos relacional (ej. PostgreSQL o MySQL) diseñada para soportar la lógica de negocio de licencias, roles, y panel administrativo de la nueva versión de **Reporte Express**.

## 1. Consideraciones de Arquitectura

- **Sincronización:** Dado que la aplicación sigue enviando reportes vía SMS (offline) a los supervisores, la base de datos central servirá principalmente para **validar licencias**, **gestionar el emparejamiento (QR) entre Supervisores y Usuarios Básicos**, y el **panel administrativo web**.
- **Validación de Licencia:** La app móvil deberá conectarse a internet periódicamente (ej. al abrir la app o una vez al día) para actualizar el estado local de la licencia del supervisor y guardar esta validación en caché. Si la caché expira y no hay internet, se podría definir un periodo de gracia.
- **Gestión de Pagos:** Las suscripciones se manejarán a través de In-App Purchases (Apple/Google). El servidor deberá tener webhooks o un proceso de verificación de "receipts" (recibos) para actualizar la tabla de licencias.

---

## 2. Esquema de Base de Datos Propuesto

Se propone un modelo relacional con las siguientes tablas principales:

### Tabla: `users`
Almacena todos los usuarios del sistema, ya sean administradores del panel web, supervisores o usuarios básicos.

| Columna | Tipo | Descripción |
| :--- | :--- | :--- |
| `id` | UUID (PK) | Identificador único del usuario. |
| `email` | VARCHAR(255) | Correo electrónico para inicio de sesión (opcional para usuarios básicos si usan solo QR). |
| `password_hash` | VARCHAR(255) | Contraseña encriptada (para login web/app). |
| `phone_number` | VARCHAR(20) | Número celular (importante para que el usuario básico sepa a dónde enviar el SMS). |
| `role` | ENUM | `'ADMIN'`, `'SUPERVISOR'`, `'BASIC_USER'`. |
| `supervisor_id` | UUID (FK) | Relación recursiva a `users(id)`. Nulo a menos que el rol sea `BASIC_USER` y esté enlazado. |
| `qr_code_token` | VARCHAR(255) | Token único generado para que el supervisor invite usuarios básicos (se regenera por seguridad). |
| `created_at` | TIMESTAMP | Fecha de registro. |

### Tabla: `licenses`
Almacena el estado y el historial de la licencia/suscripción de un Supervisor.

| Columna | Tipo | Descripción |
| :--- | :--- | :--- |
| `id` | UUID (PK) | Identificador único de la licencia. |
| `user_id` | UUID (FK) | Referencia al Supervisor (`users.id`). |
| `plan_type` | ENUM | `'TRIAL'`, `'MONTHLY'`, `'YEARLY'`, `'LIFETIME'`. |
| `status` | ENUM | `'ACTIVE'`, `'EXPIRED'`, `'CANCELLED'`, `'PAST_DUE'`. |
| `valid_until` | TIMESTAMP | Fecha y hora en que expira la licencia. Para 'LIFETIME' puede ser nulo o una fecha muy lejana. |
| `platform_source`| ENUM | `'APPLE'`, `'GOOGLE'`, `'MANUAL'`. |
| `created_at` | TIMESTAMP | Fecha de adquisición. |

### Tabla: `transactions`
(Opcional pero recomendada) Historial de pagos para el panel administrativo y auditorías.

| Columna | Tipo | Descripción |
| :--- | :--- | :--- |
| `id` | UUID (PK) | Identificador de la transacción. |
| `license_id` | UUID (FK) | Referencia a `licenses.id`. |
| `amount` | DECIMAL(10,2) | Monto pagado (120.00, 1200.00, 6000.00). |
| `currency` | VARCHAR(3) | `'MXN'`. |
| `platform_receipt`| TEXT | Recibo u orden de compra generado por Apple/Google (para validaciones). |
| `transaction_date`| TIMESTAMP | Fecha de pago. |

---

## 3. Lógica de Negocio y Flujos

### A. Periodo de Prueba (Trial)
1. Al instalar la app y registrarse como Supervisor, se inserta un registro en `users` con `role = 'SUPERVISOR'`.
2. Automáticamente se inserta un registro en `licenses` con `plan_type = 'TRIAL'`, `status = 'ACTIVE'` y `valid_until = NOW() + 30 days`.

### B. Enlace de Usuarios Básicos
1. El Supervisor en su app (si su licencia está 'ACTIVE') abre un modal que genera un Código QR. Este código QR contiene su `qr_code_token` y su número de teléfono.
2. El Usuario Básico, en la pantalla inicial "Landing", elige la opción "Escanear QR de Supervisor".
3. La app envía el token al backend; si es válido, el backend crea (o actualiza) el registro del Usuario Básico con `supervisor_id = ID_DEL_SUPERVISOR`.
4. El teléfono del Usuario Básico guarda localmente el número de teléfono del Supervisor para el envío de los reportes por SMS.

### C. Restricción de Envío de SMS
Antes de enviar el reporte por SMS, la app del Usuario Básico debe:
1. Comprobar si tiene configurado un `supervisor_id` o número de destino localmente. Si no, muestra error.
2. Realizar una consulta ligera al backend (si hay internet disponible) para revisar si el supervisor enlazado tiene una licencia activa.
3. Si la licencia no es válida, la app muestra una alerta y bloquea el envío de los mensajes (SMS) del reporte.

### D. Panel Administrativo Web
El panel web (accesible solo por usuarios con `role = 'ADMIN'`) permite:
- Gestionar Usuarios y Supervisores, viendo qué Usuarios Básicos reportan a qué Supervisor.
- Gestionar Licencias y revisar el estado de pagos/suscripciones en tiempo real.
