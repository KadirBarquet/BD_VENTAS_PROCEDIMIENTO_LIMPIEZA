USE BD_VENTAS_
GO

-- =============================================
-- PROCEDIMIENTOS ALMACENADOS Y SUS EJECUCIONES
-- =============================================
GO

-- Procedimiento para limpiar productos
CREATE PROCEDURE SP_LIMPIAR_PRODUCTOS
AS
BEGIN
    SET NOCOUNT ON
	
	---- variables para almacenar valores aleatorios
	DECLARE @TablaMarcas TABLE (Marca VARCHAR(30))
    DECLARE @TablaColores TABLE (Color VARCHAR(30))
    DECLARE @TablaModelos TABLE (Modelo VARCHAR(50))
    DECLARE @TablaProcedencias TABLE (Procedencia VARCHAR(50))
    DECLARE @TablaGrupos TABLE (GProID CHAR(10))
    DECLARE @TablaCarrocerias TABLE (TipoCarroceria VARCHAR(15))
    DECLARE @Contador INT = 0

	---- 1. OBTENER DATOS EXISTENTES PARA LISTAS
	INSERT INTO @TablaMarcas
	SELECT DISTINCT Marca 
	FROM PRODUCTOS
	WHERE Marca IS NOT NULL
	AND Marca != '' 
    AND Marca != 'Ninguno'
    AND Marca != 'NINGUNO'

	---- Colores predefinidos
	INSERT INTO @TablaColores VALUES 
    ('Negro'), ('Blanco'), ('Gris'), ('Azul'), 
    ('Rojo'), ('Plata'), ('Blanco Perla'), ('Verde'),
    ('Amarillo'), ('Naranja'), ('Morado'), ('Marrón')

	---- Obtener modelos existentes válidos
	INSERT INTO @TablaModelos
	SELECT DISTINCT Modelo 
	FROM PRODUCTOS
	WHERE Modelo IS NOT NULL
	AND Modelo != ''
	AND LEN(Modelo) > 2

	---- Procedencias normalizadas
	INSERT INTO @TablaProcedencias VALUES 
    ('Estados Unidos'), ('Japón'), ('Alemania'), ('China'),
    ('Corea del Sur'), ('México'), ('Brasil'), ('Francia'),
    ('Italia'), ('España'), ('Reino Unido'), ('Taiwán')

	---- Obtener grupos de productos válidos
	INSERT INTO @TablaGrupos
	SELECT DISTINCT GProID
	FROM GRUPOS_PROD
	WHERE Anulado = 0
	AND GProID IS NOT NULL

	---- Tipos de carrocería
	INSERT INTO @TablaCarrocerias VALUES 
    ('Nacional'), ('Importado'), ('Sedán'), ('SUV'),
    ('Camioneta'), ('Deportivo'), ('Compacto'), ('Lujo')

	---- 2. CORREGIR COLORES EXISTENTES (Normalizar nombres)
	UPDATE PRODUCTOS 
    SET Color = CASE 
        WHEN UPPER(Color) LIKE '%NEGRO%' THEN 'Negro'
        WHEN UPPER(Color) LIKE '%BLANCO%' AND UPPER(Color) LIKE '%PERLA%' THEN 'Blanco Perla'
        WHEN UPPER(Color) LIKE '%BLANCO%' THEN 'Blanco'
        WHEN UPPER(Color) LIKE '%GRIS%' THEN 'Gris'
        WHEN UPPER(Color) LIKE '%AZUL%' THEN 'Azul'
        WHEN UPPER(Color) LIKE '%ROJO%' THEN 'Rojo'
        WHEN UPPER(Color) LIKE '%PLATA%' THEN 'Plata'
        WHEN UPPER(Color) LIKE '%VERDE%' THEN 'Verde'
        WHEN UPPER(Color) LIKE '%AMARILLO%' THEN 'Amarillo'
        ELSE Color
    END
    WHERE Color IS NOT NULL

    SELECT @Contador = @Contador + @@ROWCOUNT

	---- 3. CORREGIR PROCEDENCIAS (Normalizar nombres)
	UPDATE PRODUCTOS 
    SET Procedencia = CASE 
        WHEN UPPER(Procedencia) LIKE '%USA%' OR UPPER(Procedencia) LIKE '%ESTADOS UNIDOS%' OR UPPER(Procedencia) LIKE '%EE.UU%' THEN 'Estados Unidos'
        WHEN UPPER(Procedencia) LIKE '%JAPON%' OR UPPER(Procedencia) LIKE '%JAPÓN%' THEN 'Japón'
        WHEN UPPER(Procedencia) LIKE '%ALEMANIA%' THEN 'Alemania'
        WHEN UPPER(Procedencia) LIKE '%CHINA%' THEN 'China'
        WHEN UPPER(Procedencia) LIKE '%COREA%' THEN 'Corea del Sur'
        WHEN UPPER(Procedencia) LIKE '%MEXICO%' OR UPPER(Procedencia) LIKE '%MÉXICO%' THEN 'México'
        WHEN UPPER(Procedencia) LIKE '%BRASIL%' THEN 'Brasil'
        WHEN UPPER(Procedencia) LIKE '%FRANCIA%' THEN 'Francia'
        WHEN UPPER(Procedencia) LIKE '%ITALIA%' THEN 'Italia'
        WHEN UPPER(Procedencia) LIKE '%ESPAÑA%' OR UPPER(Procedencia) LIKE '%ESPANA%' THEN 'España'
        WHEN UPPER(Procedencia) LIKE '%REINO UNIDO%' OR UPPER(Procedencia) LIKE '%INGLATERRA%' THEN 'Reino Unido'
        WHEN UPPER(Procedencia) LIKE '%TAIWAN%' OR UPPER(Procedencia) LIKE '%TAIWÁN%' THEN 'Taiwán'
        ELSE Procedencia
    END
    WHERE Procedencia IS NOT NULL

    SELECT @Contador = @Contador + @@ROWCOUNT

	---- 4. ASIGNAR VALORES ALEATORIOS A LOS PRODUCTOS
	UPDATE p
    SET 
        ---- Asignar grupo de producto aleatorio
        GProID = CASE 
            WHEN p.GProID IS NULL OR p.GProID = '' OR NOT EXISTS (SELECT 1 FROM GRUPOS_PROD gp WHERE gp.GProID = p.GProID AND gp.Anulado = 0)
            THEN (SELECT TOP 1 GProID FROM @TablaGrupos ORDER BY NEWID())
            ELSE p.GProID
        END,
        
        ---- Asignar marca aleatoria (excluyendo 'Ninguno')
        Marca = CASE 
            WHEN p.Marca IS NULL OR p.Marca = '' OR UPPER(p.Marca) = 'NINGUNO'
            THEN (SELECT TOP 1 Marca FROM @TablaMarcas ORDER BY NEWID())
            ELSE p.Marca
        END,
        
        ---- Asignar color aleatorio
        Color = CASE 
            WHEN p.Color IS NULL OR p.Color = ''
            THEN (SELECT TOP 1 Color FROM @TablaColores ORDER BY NEWID())
            ELSE p.Color
        END,
        
        ---- Asignar modelo aleatorio
        Modelo = CASE 
            WHEN p.Modelo IS NULL OR p.Modelo = ''
            THEN (SELECT TOP 1 Modelo FROM @TablaModelos ORDER BY NEWID())
            ELSE p.Modelo
        END,
        
        ---- Asignar tipo de carrocería aleatorio
        TipoCarroceria = CASE 
            WHEN p.TipoCarroceria IS NULL OR p.TipoCarroceria = ''
            THEN (SELECT TOP 1 TipoCarroceria FROM @TablaCarrocerias ORDER BY NEWID())
            ELSE p.TipoCarroceria
        END,
        
        ---- Asignar procedencia aleatoria
        Procedencia = CASE 
            WHEN p.Procedencia IS NULL OR p.Procedencia = ''
            THEN (SELECT TOP 1 Procedencia FROM @TablaProcedencias ORDER BY NEWID())
            ELSE p.Procedencia
        END,
        
        ---- Asignar empaque por defecto si es nulo
        Empaque = CASE 
            WHEN p.Empaque IS NULL OR p.Empaque = ''
            THEN 'Unidad'
            ELSE p.Empaque
        END,
        
        ---- Normalizar ModeloBus (si es nulo, copiar de Modelo)
        ModeloBus = CASE 
            WHEN p.ModeloBus IS NULL OR p.ModeloBus = ''
            THEN p.Modelo
            ELSE p.ModeloBus
        END
        
    FROM PRODUCTOS p

    SELECT @Contador = @Contador + @@ROWCOUNT

	---- 5. ACTUALIZAR CAMPOS NUMÉRICOS CON VALORES POR DEFECTO SI SON NULOS
	UPDATE PRODUCTOS 
    SET 
        Peso = CASE WHEN Peso IS NULL THEN 0 ELSE Peso END,
        CostoPromedio = CASE WHEN CostoPromedio IS NULL THEN 0 ELSE CostoPromedio END,
        CostoCompra = CASE WHEN CostoCompra IS NULL THEN 0 ELSE CostoCompra END,
        Precio = CASE WHEN Precio IS NULL THEN 0 ELSE Precio END
    WHERE Peso IS NULL OR CostoPromedio IS NULL OR CostoCompra IS NULL OR Precio IS NULL

    SELECT @Contador = @Contador + @@ROWCOUNT
    
    PRINT 'Limpieza de productos completada exitosamente. ' + CAST(@Contador AS VARCHAR) + ' registros procesados.'
END
GO

-- Ejecutar limpieza de productos
EXEC SP_LIMPIAR_PRODUCTOS
GO

-- Procedimiento para verificar resultados de productos
CREATE PROCEDURE SP_VERIFICAR_PRODUCTOS
AS
BEGIN
	SELECT 
        COUNT(*) as TotalProductos,
        COUNT(DISTINCT Marca) as MarcasDistintas,
        COUNT(DISTINCT Color) as ColoresDistintas,
        COUNT(DISTINCT Procedencia) as ProcedenciasDistintas,
        COUNT(DISTINCT GProID) as GruposDistintos,
        SUM(CASE WHEN Marca IS NULL OR Marca = '' THEN 1 ELSE 0 END) as MarcasNulas,
        SUM(CASE WHEN Color IS NULL OR Color = '' THEN 1 ELSE 0 END) as ColoresNulos,
        SUM(CASE WHEN Procedencia IS NULL OR Procedencia = '' THEN 1 ELSE 0 END) as ProcedenciasNulas
    FROM PRODUCTOS

	---- Mostrar distribución de colores
    SELECT Color, COUNT(*) as Cantidad
    FROM PRODUCTOS
    GROUP BY Color
    ORDER BY Cantidad DESC
    
    ---- Mostrar distribución de procedencias
    SELECT Procedencia, COUNT(*) as Cantidad
    FROM PRODUCTOS
    GROUP BY Procedencia
    ORDER BY Cantidad DESC
END
GO

-- Ejecutar verificación de productos
EXEC SP_VERIFICAR_PRODUCTOS
GO

-- Procedimiento para limpieza de clientes
CREATE PROCEDURE SP_LIMPIEZA_CLIENTES
AS
BEGIN
    SET NOCOUNT ON
    
    DECLARE @TablaZonas TABLE (ZonaID CHAR(10))
    DECLARE @TablaGruposCli TABLE (GrupoClID CHAR(10))
    DECLARE @TablaEmpleados TABLE (EmpleadoID CHAR(10))
    DECLARE @Contador INT = 0

    -- 1. OBTENER DATOS VÁLIDOS DE TABLAS RELACIONADAS
    INSERT INTO @TablaZonas 
    SELECT DISTINCT ZonaID 
    FROM ZONAS 
    WHERE Anulado = 0 
    AND ZonaID IS NOT NULL 
    AND ZonaID != ''
    
    INSERT INTO @TablaGruposCli 
    SELECT DISTINCT GrupoClID 
    FROM GRUPOS_CLI 
    WHERE Anulado = 0 
    AND GrupoClID IS NOT NULL 
    AND GrupoClID != ''
    
    INSERT INTO @TablaEmpleados 
    SELECT DISTINCT EmpleadoID 
    FROM EMPLEADOS 
    WHERE Anulado = 0 
    AND EmpleadoID IS NOT NULL 
    AND EmpleadoID != ''

    -- 2. NORMALIZAR Y LIMPIAR DATOS EXISTENTES
    -- Limpiar espacios en blanco excesivos en Dirección
    UPDATE CLIENTES 
    SET Dirección = LTRIM(RTRIM(REPLACE(REPLACE(REPLACE(Dirección, '  ', ' '), '   ', ' '), '    ', ' ')))
    WHERE Dirección IS NOT NULL

    -- LIMPIEZA DE TELÉFONOS CORREGIDA (sin función externa)
    UPDATE CLIENTES 
    SET Teléfono1 = CASE 
        WHEN Teléfono1 IS NULL THEN NULL
        WHEN Teléfono1 = '' THEN NULL
        ELSE 
            -- Remover texto como FAX, TEL, etc. y limpiar caracteres
            REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(
                LTRIM(RTRIM(Teléfono1)),
                'FAX', ''),
                'TEL', ''),
                'TELEFONO', ''),
                'CEL', ''),
                'CELULAR', ''),
            ' ', '')  -- Remover espacios
    END
    WHERE Teléfono1 IS NOT NULL AND Teléfono1 != ''

    -- 3. CORREGIR INTEGRIDAD REFERENCIAL Y ASIGNAR VALORES ALEATORIOS
    UPDATE C
    SET 
        -- Asignar ZonaID aleatoria si es nula o no existe
        ZonaID = CASE 
            WHEN C.ZonaID IS NULL OR C.ZonaID = '' OR NOT EXISTS (SELECT 1 FROM ZONAS Z WHERE Z.ZonaID = C.ZonaID AND Z.Anulado = 0)
            THEN (SELECT TOP 1 ZonaID FROM @TablaZonas ORDER BY NEWID())
            ELSE C.ZonaID
        END,
        
        -- Asignar GrupoClID aleatorio si es nulo o no existe
        GrupoClID = CASE 
            WHEN C.GrupoClID IS NULL OR C.GrupoClID = '' OR NOT EXISTS (SELECT 1 FROM GRUPOS_CLI GC WHERE GC.GrupoClID = C.GrupoClID AND GC.Anulado = 0)
            THEN (SELECT TOP 1 GrupoClID FROM @TablaGruposCli ORDER BY NEWID())
            ELSE C.GrupoClID
        END,
        
        -- Asignar EmpleadoID aleatorio si es nulo o no existe
        EmpleadoID = CASE 
            WHEN C.EmpleadoID IS NULL OR C.EmpleadoID = '' OR NOT EXISTS (SELECT 1 FROM EMPLEADOS E WHERE E.EmpleadoID = C.EmpleadoID AND E.Anulado = 0)
            THEN (SELECT TOP 1 EmpleadoID FROM @TablaEmpleados ORDER BY NEWID())
            ELSE C.EmpleadoID
        END,
        
        -- Asignar dirección por defecto si es nula
        Dirección = CASE 
            WHEN C.Dirección IS NULL OR C.Dirección = ''
            THEN 'Dirección no especificada'
            ELSE C.Dirección
        END,
        
        -- Asignar nombre por defecto si es nulo
        Nombre = CASE 
            WHEN C.Nombre IS NULL OR C.Nombre = ''
            THEN 'CLIENTE ' + C.Código
            ELSE C.Nombre
        END,
        
        -- Asignar fecha por defecto si es nula
        Fecha = CASE 
            WHEN C.Fecha IS NULL
            THEN GETDATE()
            ELSE C.Fecha
        END,
        
        -- Normalizar campos numéricos
        TasaDescuento = CASE WHEN C.TasaDescuento IS NULL THEN 0 ELSE C.TasaDescuento END,
        Cupo = CASE WHEN C.Cupo IS NULL THEN 0 ELSE C.Cupo END,
        PagosVencidos = CASE WHEN C.PagosVencidos IS NULL THEN 0 ELSE C.PagosVencidos END,
        DiasVencido = CASE WHEN C.DiasVencido IS NULL THEN 0 ELSE C.DiasVencido END,
        DiasVencidos = CASE WHEN C.DiasVencidos IS NULL THEN 0 ELSE C.DiasVencidos END
        
    FROM CLIENTES C
    
    -- 4. VERIFICAR QUE NO QUEDEN CLIENTES CON DATOS INCONSISTENTES
    UPDATE CLIENTES 
    SET ZonaID = (SELECT TOP 1 ZonaID FROM @TablaZonas ORDER BY NEWID())
    WHERE ZonaID NOT IN (SELECT ZonaID FROM @TablaZonas)
    OR ZonaID IS NULL OR ZonaID = ''
    
    UPDATE CLIENTES 
    SET GrupoClID = (SELECT TOP 1 GrupoClID FROM @TablaGruposCli ORDER BY NEWID())
    WHERE GrupoClID NOT IN (SELECT GrupoClID FROM @TablaGruposCli)
    OR GrupoClID IS NULL OR GrupoClID = ''
    
    -- 5. CONTAR REGISTROS ACTUALIZADOS
    SELECT @Contador = @@ROWCOUNT
    
    PRINT 'Limpieza de clientes completada. ' + CAST(@Contador AS VARCHAR) + ' registros procesados.';
END
GO

-- Ejecutar limpieza de clientes
EXEC SP_LIMPIEZA_CLIENTES
GO

-- Procedimiento para verificación rápida de clientes
CREATE PROCEDURE SP_VERIFICAR_CLIENTES
AS
BEGIN
    SET NOCOUNT ON
    
    -- Verificación básica de integridad
    SELECT 
        'ESTADO ACTUAL' as Tipo,
        (SELECT COUNT(*) FROM CLIENTES) as TotalClientes,
        (SELECT COUNT(*) FROM CLIENTES C 
         INNER JOIN ZONAS Z ON C.ZonaID = Z.ZonaID 
         INNER JOIN GRUPOS_CLI GC ON C.GrupoClID = GC.GrupoClID) as ClientesConIntegridad,
        (SELECT COUNT(*) FROM CLIENTES WHERE ZonaID IS NULL OR ZonaID = '') as SinZona,
        (SELECT COUNT(*) FROM CLIENTES WHERE GrupoClID IS NULL OR GrupoClID = '') as SinGrupo,
        (SELECT COUNT(*) FROM CLIENTES WHERE EmpleadoID IS NULL OR EmpleadoID = '') as SinEmpleado
    
    -- Ejecutar la consulta problemática original
    SELECT 'CONSULTA ORIGINAL' as Tipo, COUNT(*) as Resultado
    FROM CLIENTES C
    JOIN ZONAS Z ON C.ZonaID = Z.ZonaID
    JOIN GRUPOS_CLI GC ON C.GrupoClID = GC.GrupoClID
    
    -- Mostrar algunos ejemplos de datos limpios
    SELECT TOP 5 'EJEMPLOS' as Tipo, ClienteID, Código, Nombre, ZonaID, GrupoClID, Teléfono1
    FROM CLIENTES
END
GO

-- Ejecutar verificación de clientes
EXEC SP_VERIFICAR_CLIENTES
GO

-- Procedimiento para limpieza de empleados
CREATE PROCEDURE SP_LIMPIEZA_EMPLEADOS
AS
BEGIN
    SET NOCOUNT ON
	DECLARE @TablaZona TABLE (ZonaID CHAR(10))
	DECLARE @TablaGrupoEmp TABLE (GEmpleID CHAR(10))
	DECLARE @Contador INT = 0

	-- 1. OBTENER DATOS VÁLIDOS DE TABLAS RELACIONADAS
    INSERT INTO @TablaZona
    SELECT DISTINCT ZonaID 
    FROM ZONAS 
    WHERE Anulado = 0 
    AND ZonaID IS NOT NULL 
    AND ZonaID != ''

	INSERT INTO @TablaGrupoEmp
	SELECT DISTINCT GEmpleID
	FROM GRUPOS_EMPLE
	WHERE Anulado = 0
	AND GEmpleID IS NOT NULL
	AND GEmpleID != ''

	-- 2. NORMALIZAR Y LIMPIAR DATOS EXISTENTES
    -- Limpiar espacios en blanco excesivos en Dirección
	UPDATE EMPLEADOS
	SET Dirección = LTRIM(RTRIM(REPLACE(REPLACE(REPLACE(Dirección, '  ', ' '), '   ', ' '), '    ', ' ')))
    WHERE Dirección IS NOT NULL
	
	-- Limpiar teléfonos
	UPDATE EMPLEADOS
	SET Teléfono1 = CASE 
        WHEN Teléfono1 IS NULL THEN NULL
        WHEN Teléfono1 = '' THEN NULL
        ELSE 
            REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(
                LTRIM(RTRIM(Teléfono1)),
                'FAX', ''),
                'TEL', ''),
                'TELEFONO', ''),
                'CEL', ''),
                'CELULAR', ''),
            ' ', '')
	END
	WHERE Teléfono1 IS NOT NULL AND Teléfono1 != ''

	-- Normalizar Sexo (M/F)
	UPDATE EMPLEADOS
	SET Sexo = CASE 
		WHEN Sexo IS NULL OR Sexo = '' THEN 
			CASE WHEN ABS(CHECKSUM(NEWID())) % 2 = 0 THEN 'M' ELSE 'F' END
		WHEN UPPER(Sexo) IN ('M','MASCULINO','HOMBRE') THEN 'M'
		WHEN UPPER(Sexo) IN ('F','FEMENINO','MUJER') THEN 'F'
		ELSE UPPER(LEFT(Sexo, 1))
	END;
	
	-- 3. CORREGIR INTEGRIDAD REFERENCIAL Y ASIGNAR VALORES ALEATORIOS
	UPDATE E
	SET
	   -- Asignar ZonaID aleatoria si es nula o no existe
        ZonaID = CASE 
            WHEN E.ZonaID IS NULL OR E.ZonaID = '' OR NOT EXISTS (SELECT 1 FROM ZONAS Z WHERE Z.ZonaID = E.ZonaID AND Z.Anulado = 0)
            THEN (SELECT TOP 1 ZonaID FROM @TablaZona ORDER BY NEWID())
            ELSE E.ZonaID
        END,
		
		-- Asignar GEmpleID aleatorio si es nulo o no existe
		GEmpleID = CASE 
		    WHEN E.GEmpleID IS NULL OR E.GEmpleID = '' OR NOT EXISTS (SELECT 1 FROM GRUPOS_EMPLE GE WHERE GE.GEmpleID = E.GEmpleID AND GE.Anulado = 0)
			THEN (SELECT TOP 1 GEmpleID FROM @TablaGrupoEmp ORDER BY NEWID())
			ELSE E.GEmpleID
		END,
		
		-- Asignar dirección por defecto si es nula
        Dirección = CASE 
            WHEN E.Dirección IS NULL OR E.Dirección = ''
            THEN 'Dirección no especificada'
            ELSE E.Dirección
        END,
        
        -- Asignar nombre por defecto si es nulo
        Nombre = CASE 
            WHEN E.Nombre IS NULL OR E.Nombre = ''
            THEN 'EMPLEADO ' + E.Código
            ELSE E.Nombre
        END,
		
		-- Asignar teléfono por defecto si es nulo
		Teléfono1 = CASE 
			WHEN E.Teléfono1 IS NULL OR E.Teléfono1 = ''
			THEN '099' + RIGHT('0000000' + CAST(ABS(CHECKSUM(NEWID())) % 10000000 AS VARCHAR), 7)
			ELSE E.Teléfono1
		END,
		
		-- Asignar FechaNac si es nula (entre 18 y 65 años atrás)
		FechaNac = CASE 
			WHEN E.FechaNac IS NULL
			THEN DATEADD(YEAR, - (18 + (ABS(CHECKSUM(NEWID())) % 47)), GETDATE())
			ELSE E.FechaNac
		END,
		
		-- Asignar FechaIngreso si es nula (entre 0 y 10 años atrás desde FechaNac + 18 años)
		FechaIngreso = CASE 
			WHEN E.FechaIngreso IS NULL
			THEN DATEADD(DAY, ABS(CHECKSUM(NEWID())) % 3650, 
					DATEADD(YEAR, 18, E.FechaNac))
			ELSE E.FechaIngreso
		END,
		
		-- Asignar FechaSalida solo si el empleado está anulado y no tiene fecha
		FechaSalida = CASE 
			WHEN E.Anulado = 1 AND E.FechaSalida IS NULL
			THEN DATEADD(DAY, ABS(CHECKSUM(NEWID())) % 1095, E.FechaIngreso)
			ELSE E.FechaSalida
		END,
		
		-- Asignar sueldo aleatorio (mínimo $470, máximo $3000)
		Sueldo = CASE 
			WHEN E.Sueldo IS NULL
			THEN 470.00 + (ABS(CHECKSUM(NEWID())) % 2530) + (ABS(CHECKSUM(NEWID())) % 100) / 100.0
			ELSE E.Sueldo
		END
		
	FROM EMPLEADOS E
	
	-- 4. VERIFICAR QUE NO QUEDEN EMPLEADOS CON DATOS INCONSISTENTES
    UPDATE EMPLEADOS 
    SET ZonaID = (SELECT TOP 1 ZonaID FROM @TablaZona ORDER BY NEWID())
    WHERE ZonaID NOT IN (SELECT ZonaID FROM @TablaZona)
    OR ZonaID IS NULL OR ZonaID = ''
    
    UPDATE EMPLEADOS 
    SET GEmpleID = (SELECT TOP 1 GEmpleID FROM @TablaGrupoEmp ORDER BY NEWID())
    WHERE GEmpleID NOT IN (SELECT GEmpleID FROM @TablaGrupoEmp)
    OR GEmpleID IS NULL OR GEmpleID = ''
    
    -- 5. CONTAR REGISTROS ACTUALIZADOS
    SELECT @Contador = @@ROWCOUNT
    
    PRINT 'Limpieza de empleados completada. ' + CAST(@Contador AS VARCHAR) + ' registros procesados.';
END
GO

-- Ejecutar limpieza de empleados
EXEC SP_LIMPIEZA_EMPLEADOS
GO

-- Procedimiento para verificación rápida de empleados
CREATE PROCEDURE SP_VERIFICAR_EMPLEADOS
AS
BEGIN
    SET NOCOUNT ON
    
    -- Verificación básica de integridad
    SELECT 
        'ESTADO ACTUAL EMPLEADOS' as Tipo,
        (SELECT COUNT(*) FROM EMPLEADOS) as TotalEmpleados,
        (SELECT COUNT(*) FROM EMPLEADOS E 
         INNER JOIN GRUPOS_EMPLE GE ON E.GEmpleID = GE.GEmpleID 
         INNER JOIN ZONAS Z ON E.ZonaID = Z.ZonaID) as EmpleadosConIntegridad,
        (SELECT COUNT(*) FROM EMPLEADOS WHERE ZonaID IS NULL OR ZonaID = '') as SinZona,
        (SELECT COUNT(*) FROM EMPLEADOS WHERE GEmpleID IS NULL OR GEmpleID = '') as SinGrupo,
        (SELECT COUNT(*) FROM EMPLEADOS WHERE Teléfono1 IS NULL OR Teléfono1 = '') as SinTelefono,
        (SELECT COUNT(*) FROM EMPLEADOS WHERE Sueldo IS NULL) as SinSueldo
    
    -- Ejecutar la consulta problemática original
    SELECT 'CONSULTA ORIGINAL' as Tipo, COUNT(*) as Resultado
    FROM EMPLEADOS E
    JOIN GRUPOS_EMPLE GE ON E.GEmpleID = GE.GEmpleID
    JOIN ZONAS Z ON E.ZonaID = Z.ZonaID
    
    -- Mostrar estadísticas básicas de sueldos
    SELECT 'ESTADÍSTICAS SUELDOS' as Tipo,
        MIN(Sueldo) as SueldoMinimo,
        MAX(Sueldo) as SueldoMaximo,
        AVG(Sueldo) as SueldoPromedio,
        COUNT(*) as TotalConSueldo
    FROM EMPLEADOS
    
    -- Mostrar algunos ejemplos de datos limpios
    SELECT TOP 3 'EJEMPLOS EMPLEADOS' as Tipo, 
        EmpleadoID, Código, Nombre, ZonaID, GEmpleID, 
        Teléfono1, Sexo, EstadoCivil, Sueldo
    FROM EMPLEADOS
END
GO

-- Ejecutar verificación de empleados
EXEC SP_VERIFICAR_EMPLEADOS
GO

-- =============================================
-- CONSULTAS DE VERIFICACIÓN
-- =============================================

-- Consultas generales de tablas
SELECT * FROM CLIENTES
SELECT * FROM PRODUCTOS
SELECT * FROM EMPLEADOS
GO

-- Consulta de productos 
SELECT P.ProductoID, P.Nombre 'Producto', G.Nombre 'Grupo',
       P.Marca, P.Color, P.Modelo, P.TipoCarroceria, P.Procedencia
FROM PRODUCTOS P 
JOIN GRUPOS_PROD G ON P.GProID = G.GProID
GO

-- Consulta de clientes con edad
SELECT C.ClienteID, C.Nombre 'Cliente', G.Nombre 'Grupo',
       Z.Nombre 'Zona', C.nacimiento, C.Cupo,
	   DATEDIFF(YEAR, C.nacimiento, GETDATE()) 'Edad'
FROM CLIENTES C
JOIN GRUPOS_CLI G ON C.GrupoClID = G.GrupoClID
JOIN ZONAS Z ON C.ZonaID = Z.ZonaID
GO

-- Consulta de empleados con edad
SELECT E.EmpleadoID, E.Nombre 'Empleado', GE.Nombre 'Grupo',
       Z.Nombre 'Zona', E.Sexo, E.FechaNac, 
	   DATEDIFF(YEAR, E.FechaNac, GETDATE()) 'Edad',
	   E.EstadoCivil, E.FechaIngreso, E.FechaSalida, E.Anulado
FROM EMPLEADOS E
JOIN GRUPOS_EMPLE GE ON E.GEmpleID = GE.GEmpleID
JOIN ZONAS Z ON E.ZonaID = Z.ZonaID
GO

SELECT * FROM BODEGAS
SELECT * FROM SUCURSALES
GO

SELECT B.BodegaID, B.Código, B.Nombre 'Bodega', S.Nombre 'Sucursal'
FROM BODEGAS B
JOIN SUCURSALES S ON B.Sucursal = S.Código 
GO