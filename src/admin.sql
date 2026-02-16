-- Lab 12: Backup y Seguridad
-- Conectate a la base de datos: \c lab_backup_sec
-- Completa cada ejercicio reemplazando los comentarios con tu codigo SQL
-- NOTA: Algunos ejercicios requieren comandos de shell (pg_dump).
--       Ejecuealos en la terminal, no en psql.

-- =============================================================================
-- EJERCICIO 1: Backup con pg_dump
-- Ejecuta el siguiente comando en la TERMINAL (no en psql) para crear un
-- backup de la base de datos lab_backup_sec:
--
--   pg_dump -U postgres -h localhost lab_backup_sec > backup.sql
--
-- Luego, verifica que el archivo se creo ejecutando en la terminal:
--   ls -la backup.sql
--
-- Escribe aqui el comando pg_dump que utilizaste (como comentario):
-- =============================================================================

-- pg_dump -U postgres -h localhost lab_backup_sec > backup.sql


-- =============================================================================
-- EJERCICIO 2: Crear rol de solo lectura
-- Crea un rol llamado 'lector' con capacidad de LOGIN y password 'lector123'.
-- =============================================================================

-- Escribe tu codigo aqui:


-- =============================================================================
-- EJERCICIO 3: Otorgar permisos de lectura
-- Otorga permisos de SELECT sobre la tabla empleados_confidencial al rol 'lector'.
-- Tambien otorga USAGE sobre el schema public.
-- =============================================================================

-- Escribe tu codigo aqui:


-- =============================================================================
-- EJERCICIO 4: Revocar permisos de escritura
-- Revoca explicitamente los permisos de INSERT, UPDATE y DELETE sobre la tabla
-- empleados_confidencial del rol 'lector'.
-- (Esto asegura que el rol solo pueda leer, no modificar datos.)
-- =============================================================================

-- Escribe tu codigo aqui:


-- =============================================================================
-- EJERCICIO 5: Crear rol de escritura
-- Crea un rol llamado 'escritor' con capacidad de LOGIN y password 'escritor123'.
-- Otorgale permisos de SELECT, INSERT y UPDATE sobre la tabla empleados_confidencial.
-- Tambien otorga USAGE sobre el schema public y USAGE, SELECT sobre la secuencia
-- empleados_confidencial_id_seq (necesario para INSERT con SERIAL).
-- =============================================================================

-- Escribe tu codigo aqui:


-- =============================================================================
-- EJERCICIO 6: Verificar permisos
-- Usa SET ROLE para cambiar al rol 'lector' y prueba:
--   a) SELECT * FROM empleados_confidencial LIMIT 3; (deberia funcionar)
--   b) INSERT INTO empleados_confidencial (nombre, email, salario, departamento)
--      VALUES ('Test User', 'test@test.com', 1000000, 'Test'); (deberia fallar)
-- Luego regresa al rol postgres con RESET ROLE;
--
-- Despues, cambia al rol 'escritor' y prueba:
--   c) INSERT INTO empleados_confidencial (nombre, email, salario, departamento)
--      VALUES ('Nuevo Empleado', 'nuevo@empresa.com', 3500000, 'Ingenieria');
--      (deberia funcionar)
--   d) DELETE FROM empleados_confidencial WHERE nombre = 'Nuevo Empleado';
--      (deberia fallar - escritor no tiene DELETE)
-- Regresa al rol postgres con RESET ROLE;
-- =============================================================================

-- Escribe tu codigo aqui:

