-- Lab 12: Backup y Seguridad - Inicializacion de base de datos
-- Base de datos: lab_backup_sec

DROP DATABASE IF EXISTS lab_backup_sec;
CREATE DATABASE lab_backup_sec;
\c lab_backup_sec

-- Tabla de empleados con datos confidenciales
CREATE TABLE empleados_confidencial (
    id SERIAL PRIMARY KEY,
    nombre VARCHAR(100) NOT NULL,
    email VARCHAR(150) NOT NULL,
    salario DECIMAL(10,2) NOT NULL,
    departamento VARCHAR(50) NOT NULL
);

-- Tabla de log de auditoria
CREATE TABLE audit_log (
    id SERIAL PRIMARY KEY,
    tabla VARCHAR(50) NOT NULL,
    operacion VARCHAR(10) NOT NULL,
    usuario VARCHAR(50) NOT NULL,
    fecha TIMESTAMP DEFAULT NOW()
);

-- Insertar 20 empleados
INSERT INTO empleados_confidencial (nombre, email, salario, departamento) VALUES
('Ana Martinez', 'ana.martinez@empresa.com', 4500000.00, 'Ingenieria'),
('Carlos Lopez', 'carlos.lopez@empresa.com', 3800000.00, 'Ventas'),
('Diana Ramirez', 'diana.ramirez@empresa.com', 5200000.00, 'Ingenieria'),
('Eduardo Silva', 'eduardo.silva@empresa.com', 3200000.00, 'Soporte'),
('Fernanda Torres', 'fernanda.torres@empresa.com', 6100000.00, 'Gerencia'),
('Gabriel Herrera', 'gabriel.herrera@empresa.com', 4100000.00, 'Ingenieria'),
('Helena Castro', 'helena.castro@empresa.com', 3500000.00, 'Marketing'),
('Ivan Morales', 'ivan.morales@empresa.com', 4800000.00, 'Ingenieria'),
('Julia Reyes', 'julia.reyes@empresa.com', 3900000.00, 'Ventas'),
('Kevin Ortiz', 'kevin.ortiz@empresa.com', 3000000.00, 'Soporte'),
('Laura Mendoza', 'laura.mendoza@empresa.com', 5500000.00, 'Gerencia'),
('Miguel Vargas', 'miguel.vargas@empresa.com', 4200000.00, 'Ingenieria'),
('Natalia Rios', 'natalia.rios@empresa.com', 3600000.00, 'Marketing'),
('Oscar Pena', 'oscar.pena@empresa.com', 4000000.00, 'Ventas'),
('Patricia Gomez', 'patricia.gomez@empresa.com', 7200000.00, 'Gerencia'),
('Ricardo Diaz', 'ricardo.diaz@empresa.com', 3100000.00, 'Soporte'),
('Sandra Ruiz', 'sandra.ruiz@empresa.com', 4600000.00, 'Ingenieria'),
('Tomas Jimenez', 'tomas.jimenez@empresa.com', 3400000.00, 'Marketing'),
('Ursula Navarro', 'ursula.navarro@empresa.com', 4900000.00, 'Ingenieria'),
('Victor Paredes', 'victor.paredes@empresa.com', 3700000.00, 'Ventas');

-- Insertar algunos registros de auditoria iniciales
INSERT INTO audit_log (tabla, operacion, usuario, fecha) VALUES
('empleados_confidencial', 'INSERT', 'admin', NOW() - INTERVAL '5 days'),
('empleados_confidencial', 'INSERT', 'admin', NOW() - INTERVAL '5 days'),
('empleados_confidencial', 'UPDATE', 'admin', NOW() - INTERVAL '3 days'),
('empleados_confidencial', 'SELECT', 'rrhh_user', NOW() - INTERVAL '2 days'),
('empleados_confidencial', 'SELECT', 'gerente', NOW() - INTERVAL '1 day');

-- Limpiar roles previos si existen (para re-ejecucion limpia)
DO $$
BEGIN
    -- Revocar permisos antes de eliminar roles
    EXECUTE 'REVOKE ALL ON ALL TABLES IN SCHEMA public FROM lector' ;
EXCEPTION WHEN OTHERS THEN NULL;
END $$;

DO $$
BEGIN
    EXECUTE 'REVOKE ALL ON ALL TABLES IN SCHEMA public FROM escritor' ;
EXCEPTION WHEN OTHERS THEN NULL;
END $$;

DO $$
BEGIN
    DROP ROLE IF EXISTS lector;
EXCEPTION WHEN OTHERS THEN NULL;
END $$;

DO $$
BEGIN
    DROP ROLE IF EXISTS escritor;
EXCEPTION WHEN OTHERS THEN NULL;
END $$;

-- Verificar datos
DO $$
DECLARE
    emp_count INT;
    log_count INT;
BEGIN
    SELECT COUNT(*) INTO emp_count FROM empleados_confidencial;
    SELECT COUNT(*) INTO log_count FROM audit_log;
    RAISE NOTICE 'Empleados: %, Registros de auditoria: %', emp_count, log_count;
END $$;
