# Análisis de Datos del Sistema — Agencia Espanito

**Proyecto Intermodular ASIR 1º | Módulo 0372 – Gestión de Bases de Datos**
**Estudiante:** Yassin Mansouri
**Empresa simulada:** Agencia Espanito – Servicios Educativos y Migratorios

---

## 1. Descripción del sistema

La Agencia Espanito es una agencia de envío de estudiantes que gestiona el proceso completo de admisión universitaria y migración educativa hacia Europa. Sus servicios principales son: admisión a universidades europeas, tramitación de visados de estudios, gestión de alojamiento y asesoramiento académico personalizado.

La base de datos `espanito_db` da soporte a todas estas operaciones y almacena la información necesaria para gestionar cada caso desde el primer contacto del estudiante hasta su llegada al país de destino.

---

## 2. Información que almacena el sistema

El sistema almacena **11 tipos de entidades** organizadas en tablas relacionadas:

### 2.1 Asesores
**Qué se guarda:** datos personales, email, teléfono, especialidad por país y estado activo/inactivo.
**Por qué es necesaria:** cada estudiante tiene un asesor asignado que gestiona su expediente completo. Sin esta tabla no es posible saber quién es responsable de cada caso.
**Relación con el sistema:** tabla central desde la que dependen estudiantes, citas y verificación de documentos.

### 2.2 Universidades
**Qué se guarda:** nombre, país, ciudad, ranking mundial y sitio web oficial.
**Por qué es necesaria:** la agencia trabaja con instituciones europeas concretas y necesita mantener un catálogo actualizado de sus socios académicos.
**Relación con el sistema:** cada programa académico pertenece a una universidad.

### 2.3 Programas
**Qué se guarda:** nombre del programa, nivel (licenciatura/maestría/doctorado), duración, coste anual, idioma y plazas disponibles.
**Por qué es necesaria:** los estudiantes solicitan programas concretos, no solo universidades. El coste y las plazas son datos críticos para el asesoramiento.
**Relación con el sistema:** conecta universidades con solicitudes de estudiantes.

### 2.4 Estudiantes
**Qué se guarda:** datos personales, pasaporte (número y caducidad), nivel educativo, idiomas, nota media y fecha de registro.
**Por qué es necesaria:** es la entidad principal del negocio. Toda la operativa de la agencia gira alrededor del estudiante.
**Relación con el sistema:** se relaciona con todas las demás tablas (solicitudes, visa, alojamiento, documentos, citas, pagos).

### 2.5 Solicitudes
**Qué se guarda:** qué estudiante solicita qué programa, en qué fecha, con qué estado (Pendiente/En_proceso/Aceptada/Rechazada) y con qué prioridad.
**Por qué es necesaria:** es el núcleo del servicio de admisión. Permite seguir el progreso de cada candidatura y gestionar múltiples opciones por estudiante.
**Relación con el sistema:** depende de estudiantes y programas; es el punto de partida de los trámites de visado.

### 2.6 Trámites de Visa
**Qué se guarda:** tipo de visado, país de destino, consulado, fechas del proceso, estado del trámite y número de expediente.
**Por qué es necesaria:** el visado es uno de los servicios más complejos y delicados de la agencia. Requiere seguimiento detallado de fechas y estados.
**Relación con el sistema:** vinculada a un estudiante y a una solicitud de admisión aceptada.

### 2.7 Alojamientos
**Qué se guarda:** nombre, tipo (residencia/piso/homestay), país, ciudad, precio mensual, plazas totales y libres.
**Por qué es necesaria:** la agencia gestiona opciones de alojamiento en todos los destinos. Las plazas disponibles se actualizan con cada reserva.
**Relación con el sistema:** tabla de catálogo, vinculada a reservas de alojamiento.

### 2.8 Reservas de Alojamiento
**Qué se guarda:** qué estudiante reserva qué alojamiento, fechas de entrada y salida, estado y precio total.
**Por qué es necesaria:** controla la asignación de alojamiento y permite saber qué plazas están ocupadas en cada período.
**Relación con el sistema:** depende de estudiantes y alojamientos.

### 2.9 Documentos
**Qué se guarda:** tipo de documento (pasaporte, título, certificado de idioma, carta de motivación...), ruta del archivo y si ha sido verificado por un asesor.
**Por qué es necesaria:** la agencia recibe y verifica documentación oficial de cada estudiante. Sin esta tabla no se puede controlar si el expediente está completo.
**Relación con el sistema:** vinculada a estudiantes y asesores verificadores.

### 2.10 Citas
**Qué se guarda:** fecha, tipo de cita (asesoramiento, visa, alojamiento), modalidad (presencial/videoconferencia/telefónica), notas y si fue completada.
**Por qué es necesaria:** la agencia opera principalmente mediante citas programadas. Es necesario registrarlas para seguimiento y control de calidad.
**Relación con el sistema:** vinculada a estudiantes y asesores.

### 2.11 Pagos
**Qué se guarda:** tipo de servicio facturado, monto, método de pago (transferencia, tarjeta, PayPal, efectivo), estado y referencia.
**Por qué es necesaria:** control financiero de todos los servicios prestados. Permite saber qué estudiantes tienen pagos pendientes y cuánto ingresa la agencia por cada servicio.
**Relación con el sistema:** vinculada a estudiantes; permite generar informes de ingresos por tipo de servicio.

---

## 3. Resumen de relaciones entre tablas

| Tabla origen         | Se relaciona con              | Tipo de relación |
|----------------------|-------------------------------|-----------------|
| asesores             | estudiantes                   | 1:N             |
| asesores             | citas                         | 1:N             |
| asesores             | documentos (verificador)      | 1:N             |
| universidades        | programas                     | 1:N             |
| programas            | solicitudes                   | 1:N             |
| estudiantes          | solicitudes                   | 1:N             |
| estudiantes          | tramites_visa                 | 1:N             |
| estudiantes          | reservas_alojamiento          | 1:N             |
| estudiantes          | documentos                    | 1:N             |
| estudiantes          | citas                         | 1:N             |
| estudiantes          | pagos                         | 1:N             |
| solicitudes          | tramites_visa                 | 1:N             |
| alojamientos         | reservas_alojamiento          | 1:N             |

---

## 4. Flujo de trabajo del sistema

El proceso estándar de un estudiante en la agencia sigue este orden:

```
1. Registro del estudiante → tabla: estudiantes
2. Primera cita con asesor → tabla: citas
3. Subida de documentos    → tabla: documentos
4. Solicitud de admisión   → tabla: solicitudes
5. Pago de gestión         → tabla: pagos
6. Resultado de admisión   → UPDATE solicitudes.estado
7. Trámite de visado       → tabla: tramites_visa
8. Reserva de alojamiento  → tabla: reservas_alojamiento
9. Partida al destino      → UPDATE reservas_alojamiento.estado
```
