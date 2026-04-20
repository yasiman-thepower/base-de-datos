# Espanito DB — Gestión de Bases de Datos (0372)
### Proyecto Intermodular · 1º ASIR · Yassin Mansouri · Prometeo by ThePower

---

## ¿Qué es este proyecto?

Base de datos relacional completa para la agencia ficticia **Espanito**, especializada en servicios educativos y migratorios. Permite gestionar de forma centralizada todos los procesos de la agencia: admisión universitaria, tramitación de visados, alojamiento en destino y asesoramiento académico.

---

## Estructura de la base de datos

La base de datos `espanito_db` contiene **11 tablas** normalizadas hasta la 3ª Forma Normal (3FN):

| Tabla | Descripción |
|---|---|
| `asesores` | Personal interno de la agencia |
| `universidades` | Instituciones europeas de destino |
| `programas` | Oferta académica por universidad |
| `estudiantes` | Clientes principales de la agencia |
| `solicitudes` | Candidaturas de admisión |
| `tramites_visa` | Seguimiento del proceso de visado |
| `alojamientos` | Opciones habitacionales en destino |
| `reservas_alojamiento` | Reservas de alojamiento por estudiante |
| `documentos` | Expediente documental de cada estudiante |
| `citas` | Sesiones de asesoramiento |
| `pagos` | Registro económico de todos los servicios |

### Diagrama de relaciones simplificado

```
ASESORES ──< ESTUDIANTES >──< SOLICITUDES >── PROGRAMAS >── UNIVERSIDADES
                  │               │
                  │               └──< TRAMITES_VISA
                  │
                  ├──< DOCUMENTOS
                  ├──< CITAS >── ASESORES
                  ├──< PAGOS
                  └──< RESERVAS_ALOJAMIENTO >── ALOJAMIENTOS
```

---

## Cómo ejecutar

```bash
# 1. Conectar a MySQL 8.0
mysql -u root -p

# 2. Ejecutar el script completo (crea BD, tablas, datos y consultas)
source espanito_db.sql
```

El script se divide en 4 secciones ejecutables en orden:
1. Creación de la base de datos y tablas
2. Inserción de datos de ejemplo
3. Consultas y explotación de datos
4. Administración (usuarios, índices, mantenimiento)

---

## Datos de ejemplo incluidos

| Entidad | Registros |
|---|---|
| Asesores | 4 |
| Universidades europeas | 8 (TUM, UCL, Manchester, Paris-Saclay, TU Delft...) |
| Programas académicos | 14 |
| Estudiantes | 10 |
| Solicitudes | 13 |
| Trámites de visa | 5 |
| Alojamientos | 8 |
| Reservas | 5 |
| Documentos | 21 |
| Citas | 13 |
| Pagos | 15 |

---

## Consultas incluidas (12 total)

### Operativas (seguimiento diario)
| Nº | Consulta |
|---|---|
| CO-1 | Listado completo de estudiantes con asesor |
| CO-2 | Seguimiento de todas las solicitudes académicas |
| CO-3 | Estado de trámites de visa en tiempo real |
| CO-4 | Alojamientos disponibles con plazas libres |
| CO-5 | Citas pendientes con datos de contacto |
| CO-6 | Expediente completo por estudiante (visión 360°) |

### Analíticas (toma de decisiones)
| Nº | Consulta |
|---|---|
| CA-1 | Ingresos por tipo de servicio |
| CA-2 | Rendimiento y tasa de éxito por asesor |
| CA-3 | Tasa de aprobación de visados por país |
| CA-4 | Programas más solicitados (ranking demanda) |
| CA-5 | Estudiantes con documentación incompleta |
| CA-6 | Dashboard ejecutivo — resumen global del negocio |

---

## Administración

- **Usuarios**: 3 niveles de acceso (`espanito_readonly`, `espanito_app`, `espanito_admin`)
- **Backups**: comandos `mysqldump` para backup completo, estructural y por tabla
- **Índices**: 9 índices en campos de búsqueda frecuente
- **Mantenimiento**: pasaportes próximos a vencer, alojamientos llenos, tamaño de tablas

---

## Dashboard interactivo

Disponible en: [yassinasirpi.my.canva.site/bases-de-datos](https://yassinasirpi.my.canva.site/bases-de-datos)

---

*Proyecto desarrollado con MySQL 8.0 · Prometeo by ThePower FP Oficial*
