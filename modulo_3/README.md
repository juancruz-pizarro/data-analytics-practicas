# Módulo 3: Script SQL de Ingeniería de Datos

Checkpoint del curso de Data Analytics de Coderhouse. El script implementa la base **Ventas_Tech_DB** del caso TechStore.

## Archivo de entrega

[ventas_tech_db.sql](ventas_tech_db.sql)

Motor: **Microsoft SQL Server 2016 o posterior**. Herramienta de trabajo del curso: **SQL Server Management Studio (SSMS)**.

## Contenido

El archivo crea la base si no existe y organiza el ejercicio en cuatro secciones: `DROP`, `CREATE`, `INSERT` y `VALIDACIÓN`.

| Tabla | Registros de ejemplo |
|---|---:|
| `categorias` | 4 |
| `clientes` | 5 |
| `productos` | 6 |
| `ventas` | 10 |
| **Total** | **25** |

Incluye las claves primarias y foráneas, `UNIQUE` en el email, valores predeterminados de stock y estado activo, fechas `DATE` e importes `DECIMAL(10,2)` requeridos por la consigna. Los comentarios identifican las dependencias funcionales y explican el orden de las operaciones.

## Cómo ejecutarlo en SSMS

1. Conectarse a una instancia de SQL Server de práctica.
2. Abrir `ventas_tech_db.sql` y ejecutar el archivo completo con **F5**.
3. Comprobar los cuatro resultados finales: **4, 5, 6 y 10 filas**.
4. Ejecutar nuevamente el archivo completo para comprobar su repetibilidad.

Cada ejecución elimina y vuelve a crear las cuatro tablas de `Ventas_Tech_DB`, restaurando los datos de ejemplo. Los datos agregados posteriormente a esas tablas se eliminan al repetir el script.

## Validación automática

El [workflow de SQL Server](../.github/workflows/validar-sql.yml) ejecuta el mismo archivo dos veces en una instancia temporal de SQL Server 2022 Developer y verifica los cuatro conteos después de cada ejecución. El resultado de cada prueba queda disponible en [GitHub Actions](https://github.com/juancruz-pizarro/data-analytics-practicas/actions/workflows/validar-sql.yml).

## Entrega

El archivo se encuentra en la carpeta `modulo_3` de este repositorio público. El enlace del repositorio es el que se presenta en la plataforma del curso.
