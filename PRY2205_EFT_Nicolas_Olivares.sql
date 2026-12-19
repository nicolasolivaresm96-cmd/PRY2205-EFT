-- =====================================================================
-- EVALUACION FINAL TRANSVERSAL (EFT) - SEMANA 9
-- PRY2205 - Consulta de Bases de Datos
-- Estudiante: Nicolas Alejandro Olivares Menares
-- Caso de negocio: PANGOPLIN - Forma B
-- Entorno: Oracle Cloud / Oracle SQL Developer
-- =====================================================================
--
-- INSTRUCCIONES DE EJECUCION
-- 1. Este archivo reúne las sentencias de la solución por usuario.
-- 2. En una base nueva, ejecutar los bloques en el orden indicado, con
--    la conexión correspondiente. Usar Ejecutar script (F5) por bloque.
-- 3. Antes de continuar con los objetos del propietario, este debe
--    ejecutar el script de creación y población entregado por Duoc UC.
-- 4. Las claves se solicitan por sustitución: no están guardadas aquí.
--    Deben cumplir los requisitos de longitud y complejidad del encargo.
-- 5. En la base ya implementada NO volver a ejecutar el archivo completo:
--    los usuarios, roles, sinónimos, vista e índice ya existen.
--    Para comprobar resultados, ejecutar solamente los SELECT y SHOW USER.
-- =====================================================================


-- =====================================================================
-- USUARIO: ADMIN
-- CASO 1 - ESTRATEGIA DE SEGURIDAD: USUARIOS, ROLES Y PERMISOS
-- =====================================================================

SHOW USER;
SET VERIFY OFF;

-- Verificación de tablespaces de Oracle Cloud.
SELECT tablespace_name
FROM dba_tablespaces
WHERE tablespace_name IN ('DATA', 'TEMP');

-- Claves diferentes para cada cuenta:
-- Mínimo 12 caracteres, 2 mayúsculas, 1 minúscula, 2 números;
-- no deben contener el nombre del usuario.
-- En una instalación nueva, proporcionar las claves cuando se soliciten.
CREATE USER PRY2205_EFT
    IDENTIFIED BY "&CLAVE_EFT"
    DEFAULT TABLESPACE DATA
    TEMPORARY TABLESPACE TEMP
    QUOTA 10M ON DATA;

CREATE USER PRY2205_EFT_DES
    IDENTIFIED BY "&CLAVE_DES"
    DEFAULT TABLESPACE DATA
    TEMPORARY TABLESPACE TEMP
    QUOTA 10M ON DATA;

CREATE USER PRY2205_EFT_CON
    IDENTIFIED BY "&CLAVE_CON"
    DEFAULT TABLESPACE DATA
    TEMPORARY TABLESPACE TEMP
    QUOTA 10M ON DATA;

UNDEFINE CLAVE_EFT
UNDEFINE CLAVE_DES
UNDEFINE CLAVE_CON

-- Roles funcionales. Se crean sin conceder opciones administrativas.
-- En el entorno de prueba se resolvió previamente un rol homónimo
-- existente de una actividad anterior.
CREATE ROLE PRY2205_ROL_D;
CREATE ROLE PRY2205_ROL_C;

-- Privilegios de sistema: propietario de los objetos del modelo.
GRANT CREATE SESSION TO PRY2205_EFT;
GRANT CREATE TABLE TO PRY2205_EFT;
GRANT CREATE VIEW TO PRY2205_EFT;
GRANT CREATE SEQUENCE TO PRY2205_EFT;
GRANT CREATE SYNONYM TO PRY2205_EFT;
GRANT CREATE PUBLIC SYNONYM TO PRY2205_EFT;

-- Privilegios de sistema requeridos para el perfil desarrollador.
GRANT CREATE SESSION TO PRY2205_EFT_DES;
GRANT CREATE TABLE TO PRY2205_EFT_DES;
GRANT CREATE SEQUENCE TO PRY2205_EFT_DES;
GRANT CREATE TRIGGER TO PRY2205_EFT_DES;

-- El perfil de consulta solo necesita iniciar sesión.
GRANT CREATE SESSION TO PRY2205_EFT_CON;

-- Asignación de roles según las funciones de cada usuario.
GRANT PRY2205_ROL_D TO PRY2205_EFT_DES;
GRANT PRY2205_ROL_C TO PRY2205_EFT_CON;

-- Comprobaciones de usuarios, tablespaces, cuota y privilegios.
SELECT username, default_tablespace, temporary_tablespace
FROM dba_users
WHERE username IN ('PRY2205_EFT', 'PRY2205_EFT_DES', 'PRY2205_EFT_CON')
ORDER BY username;

SELECT username, tablespace_name, max_bytes / 1024 / 1024 AS cuota_mb
FROM dba_ts_quotas
WHERE username IN ('PRY2205_EFT', 'PRY2205_EFT_DES', 'PRY2205_EFT_CON')
ORDER BY username;

SELECT role
FROM dba_roles
WHERE role IN ('PRY2205_ROL_D', 'PRY2205_ROL_C')
ORDER BY role;

SELECT grantee, privilege, admin_option
FROM dba_sys_privs
WHERE grantee IN ('PRY2205_EFT', 'PRY2205_EFT_DES', 'PRY2205_EFT_CON')
ORDER BY grantee, privilege;

SELECT grantee, granted_role, admin_option
FROM dba_role_privs
WHERE grantee IN ('PRY2205_EFT_DES', 'PRY2205_EFT_CON')
ORDER BY grantee, granted_role;


-- =====================================================================
-- USUARIO: PRY2205_EFT
-- CASO 1 - MODELO, PRIVILEGIOS DE OBJETO Y SINONIMOS
-- =====================================================================

SHOW USER;

-- PASO PREVIO (solo instalación nueva):
-- Ejecutar con PRY2205_EFT el archivo original entregado en Semana 9:
-- PRY2205_EFT_S9_CreaEsquemaPoblado (forma B).sql
-- Este archivo de solución no reproduce el modelo ni sus datos de ejemplo.
-- Las tablas y secuencias deben quedar bajo el propietario PRY2205_EFT.
-- Ya fue ejecutado correctamente en el entorno de evaluación.

SELECT table_name
FROM user_tables
ORDER BY table_name;

SELECT sequence_name
FROM user_sequences
ORDER BY sequence_name;

-- Control de población: 130 clientes, 130 tarjetas, 60 transacciones,
-- 714 cuotas y 47 registros de pagos mensuales.
SELECT 'CLIENTES' AS tabla, COUNT(*) AS registros FROM CLIENTE
UNION ALL
SELECT 'TARJETAS', COUNT(*) FROM TARJETA_CLIENTE
UNION ALL
SELECT 'TRANSACCIONES', COUNT(*) FROM TRANSACCION_TARJETA_CLIENTE
UNION ALL
SELECT 'CUOTAS', COUNT(*) FROM CUOTA_TRANSAC_TARJETA_CLIENTE
UNION ALL
SELECT 'PAGOS MENSUALES', COUNT(*) FROM PAGO_MENSUAL_TARJETA_CLIENTE;

-- Privilegios de objeto para el desarrollador, agrupados en su rol.
GRANT SELECT ON CLIENTE TO PRY2205_ROL_D;
GRANT SELECT ON TARJETA_CLIENTE TO PRY2205_ROL_D;
GRANT SELECT ON TRANSACCION_TARJETA_CLIENTE TO PRY2205_ROL_D;
GRANT SELECT ON CUOTA_TRANSAC_TARJETA_CLIENTE TO PRY2205_ROL_D;
GRANT SELECT ON PAGO_MENSUAL_TARJETA_CLIENTE TO PRY2205_ROL_D;

-- DELETE permite reprocesar únicamente el período solicitado;
-- INSERT almacena el informe y SELECT permite verificarlo.
GRANT SELECT, INSERT, DELETE ON COBRO_MENSUAL_TARJETA
TO PRY2205_ROL_D;

-- Excepción justificada al uso exclusivo de roles:
-- El Caso 2 exige que el DES conceda al CON permiso de lectura sobre
-- COBRO_MENSUAL_TARJETA. Para delegar SELECT necesita un privilegio
-- directo WITH GRANT OPTION. No se le permite delegar INSERT o DELETE.
GRANT SELECT ON COBRO_MENSUAL_TARJETA
TO PRY2205_EFT_DES WITH GRANT OPTION;

-- Sinónimos públicos: se comparten entre los usuarios autorizados.
CREATE PUBLIC SYNONYM EFT_CLIENTES FOR PRY2205_EFT.CLIENTE;
CREATE PUBLIC SYNONYM EFT_TARJETAS FOR PRY2205_EFT.TARJETA_CLIENTE;
CREATE PUBLIC SYNONYM EFT_TRANSACCIONES FOR PRY2205_EFT.TRANSACCION_TARJETA_CLIENTE;
CREATE PUBLIC SYNONYM EFT_CUOTAS FOR PRY2205_EFT.CUOTA_TRANSAC_TARJETA_CLIENTE;
CREATE PUBLIC SYNONYM EFT_PAGOS FOR PRY2205_EFT.PAGO_MENSUAL_TARJETA_CLIENTE;
CREATE PUBLIC SYNONYM EFT_COBROS FOR PRY2205_EFT.COBRO_MENSUAL_TARJETA;

-- Sinónimos privados: tablas auxiliares para la vista del propietario.
CREATE SYNONYM EFT_TIPO_CLIENTE FOR PRY2205_EFT.TIPO_CLIENTE;
CREATE SYNONYM EFT_PROFESIONES FOR PRY2205_EFT.PROFESION_OFICIO;
CREATE SYNONYM EFT_COMUNAS FOR PRY2205_EFT.COMUNA;
CREATE SYNONYM EFT_REGIONES FOR PRY2205_EFT.REGION;

-- Los sinónimos simplifican nombres, pero no otorgan privilegios.
SELECT grantee, table_name, privilege, grantable
FROM user_tab_privs_made
WHERE grantee IN ('PRY2205_ROL_D', 'PRY2205_EFT_DES')
ORDER BY grantee, table_name, privilege;

SELECT owner, synonym_name, table_name
FROM all_synonyms
WHERE table_owner = 'PRY2205_EFT'
  AND owner IN ('PRY2205_EFT', 'PUBLIC')
  AND synonym_name LIKE 'EFT_%'
ORDER BY owner, synonym_name;


-- =====================================================================
-- USUARIO: PRY2205_EFT
-- CASO 3.1 - INFORMACION COMPLETA DE CLIENTES
-- =====================================================================

SHOW USER;

-- ROW_NUMBER identifica cada resultado con un correlativo.
-- MIN(nro_tarjeta) garantiza una sola tarjeta por cliente.
-- LEFT JOIN conserva los clientes que no tengan tarjeta asociada.
-- La vista es de solo lectura y se consulta ordenada por correlativo.
CREATE OR REPLACE VIEW VW_INFO_CLIENTE_COMPLETA AS
SELECT
    ROW_NUMBER() OVER (ORDER BY c.numrun) AS correlativo,
    TO_CHAR(c.numrun, 'FM99G999G999', 'NLS_NUMERIC_CHARACTERS='',.''')
        || '-' || UPPER(c.dvrun) AS run_cliente,
    INITCAP(c.pnombre || ' ' || c.appaterno) AS nombre_cliente,
    tc.nombre_tipo_cliente AS nombre_tipo_cliente,
    po.nombre_prof_ofic AS profesion,
    co.nombre_comuna AS nombre_comuna,
    r.nombre_region AS nombre_region,
    CASE
        WHEN c.cod_tipo_cliente BETWEEN 10 AND 20 THEN 'ALTO INGRESO'
        WHEN c.cod_tipo_cliente = 30 THEN 'MEDIO INGRESO'
        ELSE 'BAJO INGRESO'
    END AS segmento_ingreso,
    t.nro_tarjeta AS numero_tarjeta
FROM EFT_CLIENTES c
JOIN EFT_TIPO_CLIENTE tc
    ON c.cod_tipo_cliente = tc.cod_tipo_cliente
JOIN EFT_PROFESIONES po
    ON c.cod_prof_ofic = po.cod_prof_ofic
JOIN EFT_COMUNAS co
    ON c.cod_comuna = co.cod_comuna
   AND c.cod_provincia = co.cod_provincia
   AND c.cod_region = co.cod_region
JOIN EFT_REGIONES r
    ON c.cod_region = r.cod_region
LEFT JOIN (
    SELECT numrun, MIN(nro_tarjeta) AS nro_tarjeta
    FROM EFT_TARJETAS
    GROUP BY numrun
) t
    ON c.numrun = t.numrun
WITH READ ONLY;

-- Comprobaciones del propietario: 130 clientes.
SELECT COUNT(*) AS total_clientes
FROM VW_INFO_CLIENTE_COMPLETA;

SELECT *
FROM VW_INFO_CLIENTE_COMPLETA
ORDER BY correlativo
FETCH FIRST 15 ROWS ONLY;

-- El rol de consulta recibe solo SELECT sobre la vista.
GRANT SELECT ON VW_INFO_CLIENTE_COMPLETA TO PRY2205_ROL_C;

CREATE PUBLIC SYNONYM EFT_INFO_CLIENTES
FOR PRY2205_EFT.VW_INFO_CLIENTE_COMPLETA;

SELECT grantee, table_name, privilege, grantable
FROM user_tab_privs_made
WHERE table_name = 'VW_INFO_CLIENTE_COMPLETA'
  AND grantee = 'PRY2205_ROL_C';

SELECT owner, synonym_name, table_name
FROM all_synonyms
WHERE owner = 'PUBLIC'
  AND synonym_name = 'EFT_INFO_CLIENTES';


-- =====================================================================
-- USUARIO: PRY2205_EFT
-- CASO 3.2 - OPTIMIZACION CON INDICE Y PLANES DE EJECUCION
-- =====================================================================

SHOW USER;

-- Ejecutar el primer plan ANTES de crear el índice en una instalación nueva.
EXPLAIN PLAN SET STATEMENT_ID = 'EFT_ANTES' FOR
SELECT *
FROM VW_INFO_CLIENTE_COMPLETA
ORDER BY correlativo;

SELECT *
FROM TABLE(DBMS_XPLAN.DISPLAY('PLAN_TABLE', 'EFT_ANTES', 'TYPICAL'));

-- Índice compuesto para la subconsulta que agrupa tarjetas por RUN
-- y obtiene el menor número de tarjeta del cliente.
CREATE INDEX IDX_EFT_TARJETA_RUN
ON TARJETA_CLIENTE (numrun, nro_tarjeta);

-- Verificar que el índice se creó correctamente.
SELECT index_name, table_name, index_type, status
FROM user_indexes
WHERE index_name = 'IDX_EFT_TARJETA_RUN';

-- Segundo plan: misma consulta, después de crear el índice.
EXPLAIN PLAN SET STATEMENT_ID = 'EFT_DESPUES' FOR
SELECT *
FROM VW_INFO_CLIENTE_COMPLETA
ORDER BY correlativo;

SELECT *
FROM TABLE(DBMS_XPLAN.DISPLAY('PLAN_TABLE', 'EFT_DESPUES', 'TYPICAL'));

-- RESULTADOS OBSERVADOS EN ORACLE CLOUD
-- Antes:   plan hash 2829252957; costo 15; 130 filas estimadas.
-- Después: plan hash 366830812; costo 13; 130 filas estimadas.
-- Antes:   TABLE ACCESS FULL sobre TARJETA_CLIENTE.
-- Después: INDEX FULL SCAN sobre IDX_EFT_TARJETA_RUN.
-- Se reduce de 6 a 5 el número de accesos completos a tablas.
-- Reducción de costo estimado: (15 - 13) / 15 * 100 = 13,33 %.
-- El tiempo estimado permaneció en 1 segundo; esto demuestra una
-- mejora del costo según el optimizador, no una medición real de tiempo.
-- Los planes pueden variar según la instancia y sus estadísticas.
-- No recrear el índice ni generar nuevamente el plan "ANTES" cuando el
-- índice ya existe. Consultar los planes obtenidos en la prueba original.


-- =====================================================================
-- USUARIO: PRY2205_EFT_DES
-- CASO 1 - COMPROBACION DE ACCESOS
-- CASO 2 - COBRO MENSUAL DE TARJETAS
-- =====================================================================

SHOW USER;
SET NUMWIDTH 20
SET VERIFY OFF;

-- Acceso a las tablas necesarias mediante sinónimos públicos.
SELECT 'CLIENTES' AS tabla, COUNT(*) AS registros FROM EFT_CLIENTES
UNION ALL
SELECT 'TARJETAS', COUNT(*) FROM EFT_TARJETAS
UNION ALL
SELECT 'TRANSACCIONES', COUNT(*) FROM EFT_TRANSACCIONES
UNION ALL
SELECT 'CUOTAS', COUNT(*) FROM EFT_CUOTAS
UNION ALL
SELECT 'PAGOS', COUNT(*) FROM EFT_PAGOS
UNION ALL
SELECT 'COBROS', COUNT(*) FROM EFT_COBROS;

-- Período de simulación parametrizado: marzo de 2024.
-- Se reconstruye el inicio del período desde SYSDATE usando ADD_MONTHS.
-- Para otro mes de proceso, cambiar ANIO y MES.
DEFINE ANIO = 2024
DEFINE MES = 3

-- Eliminar solo los registros del período a reprocesar.
DELETE FROM EFT_COBROS
WHERE fecha_proceso = (&ANIO * 100 + &MES);

-- INSERT SELECT sin cláusula WITH.
-- Se agrupan cuotas y pagos independientemente por número de tarjeta
-- para no multiplicar montos ni mezclar tarjetas del mismo titular.
INSERT INTO EFT_COBROS (
    fecha_proceso,
    nro_tarjeta,
    run_cliente,
    nombre_cliente,
    cupo_total_asignado,
    cupo_disponible_antes_pago,
    valor_pago_mes,
    saldo_pago_mes_ant,
    valor_total_pagar_mes,
    cupo_disponible_dp_pago,
    fecha_ultimo_pago
)
SELECT
    TO_NUMBER(TO_CHAR(f.periodo, 'YYYYMM')) AS fecha_proceso,
    t.nro_tarjeta AS nro_tarjeta,
    TO_CHAR(c.numrun, 'FM99G999G999', 'NLS_NUMERIC_CHARACTERS='',.''')
        || '-' || UPPER(c.dvrun) AS run_cliente,
    c.pnombre || ' ' || c.appaterno AS nombre_cliente,
    ROUND(t.cupo_compra + t.cupo_super_avance) AS cupo_total_asignado,
    ROUND(t.cupo_disp_compra + t.cupo_disp_sp_avance) AS cupo_disponible_antes_pago,
    ROUND(q.valor_mes) AS valor_pago_mes,
    ROUND(NVL(p.saldo_anterior, 0)) AS saldo_pago_mes_ant,
    ROUND(q.valor_mes + NVL(p.saldo_anterior, 0)) AS valor_total_pagar_mes,
    ROUND(t.cupo_disp_compra + t.cupo_disp_sp_avance + q.valor_mes)
        AS cupo_disponible_dp_pago,
    p.ultimo_pago AS fecha_ultimo_pago
FROM EFT_CLIENTES c
JOIN EFT_TARJETAS t
    ON c.numrun = t.numrun
CROSS JOIN (
    SELECT ADD_MONTHS(
        TRUNC(SYSDATE, 'YYYY'),
        12 * (&ANIO - EXTRACT(YEAR FROM SYSDATE)) + &MES - 1
    ) AS periodo
    FROM DUAL
) f
JOIN (
    SELECT nro_tarjeta, SUM(valor_cuota) AS valor_mes
    FROM EFT_CUOTAS
    WHERE EXTRACT(YEAR FROM fecha_venc_cuota) = &ANIO
      AND EXTRACT(MONTH FROM fecha_venc_cuota) = &MES
    GROUP BY nro_tarjeta
) q
    ON t.nro_tarjeta = q.nro_tarjeta
LEFT JOIN (
    SELECT nro_tarjeta,
           SUM(
               CASE
                   WHEN anno_mes_pago < (&ANIO * 100 + &MES)
                   THEN saldo_por_pagar
                   ELSE 0
               END
           ) AS saldo_anterior,
           NVL(
               MAX(CASE WHEN monto_pagado > 0 THEN fecha_pago END),
               MAX(fecha_pago)
           ) AS ultimo_pago
    FROM EFT_PAGOS
    WHERE anno_mes_pago <= (&ANIO * 100 + &MES)
    GROUP BY nro_tarjeta
) p
    ON t.nro_tarjeta = p.nro_tarjeta;

-- Se prioriza la última fecha de pago con monto positivo.
-- Si existen registros pero ninguno tiene monto positivo, se usa su
-- última fecha registrada como referencia, porque el campo de destino
-- es NOT NULL. Esa fecha de referencia no acredita un pago efectivo.
-- Se preserva la lógica comprobada con los datos de marzo de 2024.
-- En ausencia de registros de pago, debe definirse una regla de negocio
-- para el campo obligatorio antes de procesar otros conjuntos de datos.

COMMIT;

-- Comprobaciones: se generaron 20 cobros correspondientes a 202403.
SELECT COUNT(*) AS total_registros
FROM EFT_COBROS
WHERE fecha_proceso = (&ANIO * 100 + &MES);

SELECT *
FROM EFT_COBROS
WHERE fecha_proceso = (&ANIO * 100 + &MES)
ORDER BY fecha_proceso, nro_tarjeta;

-- Verificación adicional de no duplicación de tarjetas por período.
-- Resultado esperado: ninguna fila.
SELECT fecha_proceso, nro_tarjeta, COUNT(*) AS cantidad
FROM EFT_COBROS
WHERE fecha_proceso = (&ANIO * 100 + &MES)
GROUP BY fecha_proceso, nro_tarjeta
HAVING COUNT(*) > 1;

UNDEFINE ANIO
UNDEFINE MES

-- El desarrollador concede directamente SOLO lectura al consultor.
-- Se usa el nombre calificado porque se concede sobre el objeto real.
GRANT SELECT ON PRY2205_EFT.COBRO_MENSUAL_TARJETA
TO PRY2205_EFT_CON;


-- =====================================================================
-- USUARIO: PRY2205_EFT_CON
-- COMPROBACION DE LOS INFORMES DE LOS CASOS 2 Y 3
-- =====================================================================

SHOW USER;
SET NUMWIDTH 20
SET VERIFY OFF;

-- CASO 2: consultar el informe a través del sinónimo público.
DEFINE ANIO = 2024
DEFINE MES = 3

SELECT *
FROM EFT_COBROS
WHERE fecha_proceso = (&ANIO * 100 + &MES)
ORDER BY fecha_proceso, nro_tarjeta;

SELECT COUNT(*) AS total_registros
FROM EFT_COBROS
WHERE fecha_proceso = (&ANIO * 100 + &MES);

UNDEFINE ANIO
UNDEFINE MES

-- Resultado obtenido: 20 cobros mensuales en el período 202403.

-- CASO 3: consultar la vista de lectura a través del sinónimo público.
SELECT COUNT(*) AS total_clientes
FROM EFT_INFO_CLIENTES;

SELECT *
FROM EFT_INFO_CLIENTES
ORDER BY correlativo
FETCH FIRST 10 ROWS ONLY;

SELECT segmento_ingreso, COUNT(*) AS cantidad_clientes
FROM EFT_INFO_CLIENTES
GROUP BY segmento_ingreso
ORDER BY segmento_ingreso;

-- Resultados obtenidos:
-- Total clientes: 130.
-- ALTO INGRESO: 106.
-- BAJO INGRESO: 19.
-- MEDIO INGRESO: 5.
-- El consultor tiene acceso de lectura a los informes, no de modificación.

-- =====================================================================
-- FIN DEL SCRIPT
-- =====================================================================
