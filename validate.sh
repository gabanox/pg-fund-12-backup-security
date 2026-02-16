#!/bin/bash
# Validacion - Lab 12: Backup y Seguridad

PASS=0
FAIL=0
TOTAL=6

DB="lab_backup_sec"
PSQL="psql -U postgres -h localhost -d $DB -t -A"

echo "==========================================="
echo " Lab 12: Backup y Seguridad - Validacion"
echo "==========================================="
echo ""

SQL_FILE="src/admin.sql"

if [ ! -f "$SQL_FILE" ]; then
    echo "ERROR: No se encuentra $SQL_FILE"
    exit 1
fi

# Ejecutar el archivo SQL para crear roles y permisos
$PSQL -f "$SQL_FILE" > /dev/null 2>&1

# -------------------------------------------
# Ejercicio 1: Backup con pg_dump
# -------------------------------------------
echo -n "Ejercicio 1 - Backup con pg_dump: "
if [ -f "backup.sql" ]; then
    FILE_SIZE=$(wc -c < backup.sql)
    if [ "$FILE_SIZE" -gt "100" ] 2>/dev/null; then
        echo "PASS (backup.sql creado, $FILE_SIZE bytes)"
        PASS=$((PASS + 1))
    else
        echo "FAIL (backup.sql existe pero esta vacio o muy pequeno)"
        FAIL=$((FAIL + 1))
    fi
else
    echo "FAIL (No se encontro backup.sql - ejecuta: pg_dump -U postgres -h localhost lab_backup_sec > backup.sql)"
    FAIL=$((FAIL + 1))
fi

# -------------------------------------------
# Ejercicio 2: Rol lector
# -------------------------------------------
echo -n "Ejercicio 2 - Rol 'lector' creado: "
ROLE_EXISTS=$(echo "SELECT COUNT(*) FROM pg_roles WHERE rolname = 'lector';" | $PSQL 2>/dev/null)

if [ "$ROLE_EXISTS" = "1" ]; then
    CAN_LOGIN=$(echo "SELECT rolcanlogin FROM pg_roles WHERE rolname = 'lector';" | $PSQL 2>/dev/null)
    if [ "$CAN_LOGIN" = "t" ]; then
        echo "PASS (Rol lector creado con LOGIN)"
        PASS=$((PASS + 1))
    else
        echo "FAIL (Rol lector existe pero no tiene LOGIN)"
        FAIL=$((FAIL + 1))
    fi
else
    echo "FAIL (No se encontro el rol 'lector')"
    FAIL=$((FAIL + 1))
fi

# -------------------------------------------
# Ejercicio 3: Permisos SELECT para lector
# -------------------------------------------
echo -n "Ejercicio 3 - Permisos SELECT para lector: "
HAS_SELECT=$(echo "SELECT has_table_privilege('lector', 'empleados_confidencial', 'SELECT');" | $PSQL 2>/dev/null)

if [ "$HAS_SELECT" = "t" ]; then
    echo "PASS (lector tiene SELECT sobre empleados_confidencial)"
    PASS=$((PASS + 1))
else
    echo "FAIL (lector no tiene permiso SELECT sobre empleados_confidencial)"
    FAIL=$((FAIL + 1))
fi

# -------------------------------------------
# Ejercicio 4: Revocar INSERT/UPDATE/DELETE de lector
# -------------------------------------------
echo -n "Ejercicio 4 - Revocar escritura de lector: "
HAS_INSERT=$(echo "SELECT has_table_privilege('lector', 'empleados_confidencial', 'INSERT');" | $PSQL 2>/dev/null)
HAS_UPDATE=$(echo "SELECT has_table_privilege('lector', 'empleados_confidencial', 'UPDATE');" | $PSQL 2>/dev/null)
HAS_DELETE=$(echo "SELECT has_table_privilege('lector', 'empleados_confidencial', 'DELETE');" | $PSQL 2>/dev/null)

if [ "$HAS_INSERT" = "f" ] && [ "$HAS_UPDATE" = "f" ] && [ "$HAS_DELETE" = "f" ]; then
    echo "PASS (lector NO tiene INSERT, UPDATE ni DELETE)"
    PASS=$((PASS + 1))
else
    echo "FAIL (lector aun tiene permisos de escritura: INSERT=$HAS_INSERT UPDATE=$HAS_UPDATE DELETE=$HAS_DELETE)"
    FAIL=$((FAIL + 1))
fi

# -------------------------------------------
# Ejercicio 5: Rol escritor con permisos adecuados
# -------------------------------------------
echo -n "Ejercicio 5 - Rol 'escritor' con permisos: "
ROLE_EXISTS=$(echo "SELECT COUNT(*) FROM pg_roles WHERE rolname = 'escritor';" | $PSQL 2>/dev/null)

if [ "$ROLE_EXISTS" = "1" ]; then
    HAS_SELECT=$(echo "SELECT has_table_privilege('escritor', 'empleados_confidencial', 'SELECT');" | $PSQL 2>/dev/null)
    HAS_INSERT=$(echo "SELECT has_table_privilege('escritor', 'empleados_confidencial', 'INSERT');" | $PSQL 2>/dev/null)
    HAS_UPDATE=$(echo "SELECT has_table_privilege('escritor', 'empleados_confidencial', 'UPDATE');" | $PSQL 2>/dev/null)
    HAS_DELETE=$(echo "SELECT has_table_privilege('escritor', 'empleados_confidencial', 'DELETE');" | $PSQL 2>/dev/null)

    if [ "$HAS_SELECT" = "t" ] && [ "$HAS_INSERT" = "t" ] && [ "$HAS_UPDATE" = "t" ] && [ "$HAS_DELETE" = "f" ]; then
        echo "PASS (escritor tiene SELECT+INSERT+UPDATE, NO DELETE)"
        PASS=$((PASS + 1))
    else
        echo "FAIL (Permisos incorrectos: SELECT=$HAS_SELECT INSERT=$HAS_INSERT UPDATE=$HAS_UPDATE DELETE=$HAS_DELETE)"
        FAIL=$((FAIL + 1))
    fi
else
    echo "FAIL (No se encontro el rol 'escritor')"
    FAIL=$((FAIL + 1))
fi

# -------------------------------------------
# Ejercicio 6: Verificacion con SET ROLE
# -------------------------------------------
echo -n "Ejercicio 6 - Verificacion con SET ROLE: "
# Test lector can SELECT
LECTOR_SELECT=$(echo "SET ROLE lector; SELECT COUNT(*) FROM empleados_confidencial; RESET ROLE;" | $PSQL 2>/dev/null | tail -1)

# Test lector cannot INSERT
LECTOR_INSERT=$(echo "SET ROLE lector; INSERT INTO empleados_confidencial (nombre, email, salario, departamento) VALUES ('Test', 'test@test.com', 1000000, 'Test'); RESET ROLE;" | $PSQL 2>&1)

if [ -n "$LECTOR_SELECT" ] && echo "$LECTOR_INSERT" | grep -iq "permission denied\|permiso denegado"; then
    echo "PASS (lector puede SELECT pero no INSERT)"
    PASS=$((PASS + 1))
else
    echo "FAIL (La verificacion de permisos con SET ROLE no funciona como se espera)"
    FAIL=$((FAIL + 1))
fi

# -------------------------------------------
# Resumen
# -------------------------------------------
echo ""
echo "==========================================="
echo " Resultado: $PASS/$TOTAL ejercicios correctos"
echo "==========================================="

if [ $PASS -eq $TOTAL ]; then
    echo " *** LABORATORIO COMPLETADO ***"
    exit 0
else
    echo " Revisa los ejercicios marcados como FAIL"
    exit 1
fi
