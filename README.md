# Backup y Seguridad

## Descripcion
Administracion: backup con pg_dump, restauracion, gestion de usuarios y permisos.

## Instrucciones

### Conexion a PostgreSQL
```bash
psql -U postgres -h localhost -d lab_backup_sec
# Password: postgres
```

### Ejercicios

Abre el archivo `src/admin.sql` y completa los 6 ejercicios:

1. **Backup con pg_dump**: Ejecuta `pg_dump` desde la terminal para crear un archivo de backup de la base de datos. Este ejercicio se ejecuta en la terminal, no en psql.
2. **Crear rol de solo lectura**: Crea un rol llamado `lector` con capacidad de LOGIN y una contrasena.
3. **Otorgar permisos de lectura**: Otorga SELECT sobre la tabla `empleados_confidencial` al rol `lector`.
4. **Revocar permisos de escritura**: Asegurate que `lector` NO pueda hacer INSERT, UPDATE ni DELETE.
5. **Crear rol de escritura**: Crea un rol `escritor` con permisos de SELECT, INSERT y UPDATE (pero no DELETE).
6. **Verificar permisos**: Usa `SET ROLE` para comprobar que los permisos funcionan correctamente.

### Datos disponibles

- **empleados_confidencial**: 20 empleados con datos sensibles (nombre, email, salario, departamento)
- **audit_log**: Registros de auditoria de operaciones sobre las tablas

### Conceptos clave

- **pg_dump**: Herramienta de linea de comandos para crear backups logicos de PostgreSQL
- **ROLE**: Entidad que puede poseer objetos y tener privilegios en la base de datos
- **GRANT**: Otorga permisos sobre objetos a un rol
- **REVOKE**: Revoca permisos previamente otorgados
- **SET ROLE**: Cambia temporalmente al contexto de otro rol para probar permisos
- **Principio de minimo privilegio**: Cada rol solo debe tener los permisos estrictamente necesarios

### Comandos utiles

```bash
# Crear backup
pg_dump -U postgres -h localhost lab_backup_sec > backup.sql

# Restaurar backup (en otra base de datos)
createdb -U postgres -h localhost lab_backup_sec_restored
psql -U postgres -h localhost -d lab_backup_sec_restored < backup.sql

# Ver roles existentes
\du

# Ver permisos de una tabla
\dp empleados_confidencial
```

## Validacion
```bash
./validate.sh
```
