--CreateTable
CREATE TABLE Perfiles (
    'id_perfil' SERIAL PRIMARY KEY,
    'nombre' VARCHAR(50) NOT NULL UNIQUE,
    permisos JSONB DEFAULT '{}' -- JSONB es ideal para almacenar permisos en PostreSQL (JSON en MySQL)
);

-- Inserción inicial de datos
INSERT INTO Perfiles (nombre, permisos) VALUES
('Administrador', '{"empleados": true, "nomina": true, "usuarios": true, "reportes": true}'),
('Recursos Humanos', '{"empleados": true, "nomina": true, "reportes": true, "usuarios": false}'),
('Empleado', '{"empleados": false, "nomina": false, "reportes": true, "self_service": true}');
-- Nota: Asegúrate de adaptar el tipo de dato JSONB a JSON si estás utilizando MySQL en lugar de PostgreSQL.

--CreateTable
CREATE TABLE Usuarios (
    'id_usuario' SERIAL PRIMARY KEY,
    'nombre_usuario' VARCHAR(50) NOT NULL UNIQUE,
    'contrasena' VARCHAR(255) NOT NULL, -- Almacenar el hash de la contraseña
    'id_perfil' INT NOT NULL,
    'activo' BOOLEAN DEFAULT TRUE,
    FOREIGN KEY ('id_perfil') REFERENCES Perfiles('id_perfil')
)DEFAULT CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;

--CreateTable
CREATE TABLE Empleados (
    'id_empleado' SERIAL PRIMARY KEY,
    'id_usuario' INT UNIQUE, -- Enlace 1:1 al login (puede ser NULL si no tiene acceso al sistema)
    'primer_nombre' VARCHAR(100) NOT NULL,
    'apellido' VARCHAR(100) NOT NULL,
    'documento_identidad' VARCHAR(50) NOT NULL UNIQUE,
    'email' VARCHAR(100) UNIQUE,
    'tipo_empleado' VARCHAR(20) NOT NULL CHECK (tipo_empleado IN ('Completo', 'Parcial')), -- Clave para bonos
    'fecha_contratacion' DATE NOT NULL,
    'estado' VARCHAR(20) DEFAULT 'Activo' CHECK (estado IN ('Activo', 'Inactivo', 'Permiso')),
    FOREIGN KEY ('id_usuario') REFERENCES Usuarios('id_usuario')
)DEFAULT CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;

--CreateTable
CREATE TABLE Horarios (
    'id_horario' SERIAL PRIMARY KEY,
    'nombre' VARCHAR(50) NOT NULL,
    'hora_entrada' TIME NOT NULL,
    'hora_salida' TIME NOT NULL,
    'dias_semana' VARCHAR(50) -- Ej: L-V
)DEFAULT CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;

--CreateTable
CREATE TABLE AsignacionHorarios (
    'id_asignacion' SERIAL PRIMARY KEY,
    'id_empleado' INT NOT NULL,
    'id_horario' INT NOT NULL,
    'fecha_inicio' DATE NOT NULL,
    'fecha_fin' DATE,
    FOREIGN KEY ('id_empleado') REFERENCES Empleados('id_empleado'),
    FOREIGN KEY ('id_horario') REFERENCES Horarios('id_horario')
)DEFAULT CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;

--CreateTable
CREATE TABLE Asistencias (
    'id_asistencia' BIGSERIAL PRIMARY KEY,
    'id_empleado' INT NOT NULL,
    'fecha' DATE NOT NULL,
    'hora_entrada' TIMESTAMPTZ, -- Usar TIMESTAMPTZ (o DATETIME en MySQL) para registrar hora y minuto
    'hora_salida' TIMESTAMPTZ,
    'tipo_registro' VARCHAR(20) NOT NULL, -- Ej: 'Entrada Normal', 'Salida Normal', 'Falta', 'Tarde'
    FOREIGN KEY ('id_empleado') REFERENCES Empleados('id_empleado')
)DEFAULT CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;

--CreateTable
CREATE TABLE Compensaciones (
    'id_compensacion' SERIAL PRIMARY KEY,
    'id_empleado' INT NOT NULL UNIQUE,
    'salario_base' DECIMAL(10, 2) NOT NULL,
    'moneda' VARCHAR(5) DEFAULT 'USD',
    'porcentaje_afp' DECIMAL(5, 2) NOT NULL, -- Porcentaje de deducción
    'beneficios_ley' BOOLEAN DEFAULT TRUE,
    'bono_base' DECIMAL(10, 2) DEFAULT 0.00, -- Valor base para ciertos bonos
    'fecha_actualizacion' DATE NOT NULL DEFAULT CURRENT_DATE,
    FOREIGN KEY ('id_empleado') REFERENCES Empleados('id_empleado')
)DEFAULT CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
--CreateTable
CREATE TABLE ReportesAsistencia (
    'id_reporte' SERIAL PRIMARY KEY,
    'id_empleado' INT NOT NULL,
    'mes_reporte' DATE NOT NULL, -- Usar el primer día del mes (ej: '2025-11-01')
    'dias_laborales_mes' INT NOT NULL,
    'dias_asistidos' INT NOT NULL,
    'porcentaje_asistencia' DECIMAL(5, 2) NOT NULL, -- El porcentaje calculado
    'monto_bono_asignado' DECIMAL(10, 2) DEFAULT 0.00, -- El monto del bono (ej. Gasolina, Navideño)
    'tipo_bono' VARCHAR(50), -- Ej: 'Desempeño' o NULL si no aplica
    FOREIGN KEY ('id_empleado') REFERENCES Empleados('id_empleado')
)DEFAULT CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;

--CreateTable
CREATE TABLE ComprobantesNomina (
    'id_comprobante' SERIAL PRIMARY KEY,
    'id_empleado' INT NOT NULL,
    'fecha_pago' DATE NOT NULL,
    'salario_bruto' DECIMAL(10, 2) NOT NULL,
    'deduccion_afp' DECIMAL(10, 2) DEFAULT 0.00,
    'monto_impuestos' DECIMAL(10, 2) DEFAULT 0.00,
    'total_bonos' DECIMAL(10, 2) DEFAULT 0.00, -- Incluye el bono de ReportesAsistencia
    'salario_neto' DECIMAL(10, 2) NOT NULL,
    'estado' VARCHAR(20) DEFAULT 'Pagado',
    FOREIGN KEY ('id_empleado') REFERENCES Empleados('id_empleado')
)DEFAULT CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;