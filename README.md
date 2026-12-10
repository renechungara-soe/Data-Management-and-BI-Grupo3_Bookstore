# Bookstore BI

Este proyecto analiza las ventas de una librería a partir de sus pedidos. La base transaccional `Bookstore` alimenta un almacén de datos en esquema estrella, `Bookstore_DW`. Sobre ese almacén se implementó el modelo tabular `Bookstore_OLAP` en SQL Server Analysis Services (SSAS). El modelo permite consultar cuánto se vendió y cuántos pedidos hubo por fecha, libro, cliente, ubicación o método de envío.

## Qué contiene la solución

Abre [Bookstore_BI.slnx](Bookstore_BI.slnx) en Visual Studio para trabajar con los cuatro proyectos.

| Proyecto | Función |
| --- | --- |
| [Bookstore_DB](Bookstore_DB/Bookstore_DB.sqlproj) | Define la base de origen `Bookstore`, con el catálogo de libros, clientes, pedidos y sus líneas. Incluye columnas `rowversion` para identificar cambios. |
| [Bookstore_DW](Bookstore_DW/Bookstore_DW.sqlproj) | Define la tabla de hechos y cinco dimensiones. Al publicar, crea también las tablas intermedias, los procedimientos de sincronización y la tabla de control `ETLWatermark`. |
| [Bookstore_ETL](Bookstore_ETL/Bookstore_ETL.dtproj) | Contiene seis paquetes de SQL Server Integration Services (SSIS) que cargan las dimensiones y los hechos. Cada paquete registra hasta qué versión del origen procesó y cuándo terminó correctamente. |
| [Bookstore_OLAP](Bookstore_OLAP/Model.bim) | Contiene el modelo tabular de SSAS, de nivel de compatibilidad 1700, con sus relaciones y tres medidas DAX. |

## Modelo de ventas

Cada fila de `FactOrderLine` representa **una línea de pedido**. Un pedido con tres líneas aporta tres filas al almacén y cuenta una sola vez en la medida de pedidos distintos. Las cinco dimensiones tienen relaciones de uno a muchos con la tabla de hechos.

| Dimensión | Relación con `FactOrderLine` | Ejemplos de análisis |
| --- | --- | --- |
| `DimDate` | `DateKey` → `OrderDateKey` | Ventas por año, trimestre o mes del pedido |
| `DimBook` | `BookSK` → `BookSK` | Ventas por título, editorial o idioma |
| `DimCustomer` | `CustomerSK` → `CustomerSK` | Pedidos por cliente |
| `DimAddress` | `AddressSK` → `AddressSK` | Ventas por país o ciudad de destino |
| `DimShippingMethod` | `ShippingMethodSK` → `ShippingMethodSK` | Pedidos por método de envío |

### Medidas DAX y resultados

Estos son los totales verificados en el modelo publicado con los datos de prueba y sin filtros.

| Medida | Expresión DAX | Total |
| --- | --- | ---: |
| Ventas totales | `SUM('FactOrderLine'[LineAmount])` | 153.875,38 |
| Líneas de pedido | `SUM('FactOrderLine'[LineCount])` | 15.400 |
| Pedidos distintos | `DISTINCTCOUNT('FactOrderLine'[SourceOrderID])` | 7.550 |

## Cómo ejecutar el proyecto

El entorno utilizado fue SQL Server 2025 con el motor de base de datos y Analysis Services en modo tabular en `localhost`. En Visual Studio se utilizaron SQL Server Data Tools y las extensiones de proyectos de Integration Services y Analysis Services.

1. **Preparar el origen.** Para una instalación nueva, publica `Bookstore_DB` con el nombre de base **`Bookstore`** y carga los datos de prueba. Si ya dispones de la base poblada con el esquema del proyecto, úsala como origen.
2. **Crear el almacén.** Publica `Bookstore_DW` con el nombre **`Bookstore_DW`**. La publicación ejecuta el [script de posimplementación](Bookstore_DW/etl/PostDeployment_StageTables.sql).
3. **Comprobar las conexiones.** En cada paquete SSIS, verifica que `Origen.Bookstore` apunte a `Bookstore` y `Destino.Bookstore_DW` a `Bookstore_DW`. Si usas otra instancia, actualiza el servidor en ambos administradores de conexión.
4. **Ejecutar el ETL.** En **Bookstore_ETL → Paquetes SSIS**, haz clic derecho sobre cada paquete y selecciona **Ejecutar paquete**. El orden utilizado fue `DimDate`, `DimBook`, `DimCustomer`, `DimAddress`, `DimShippingMethod` y, al final, `FactOrderLine`. El último paquete utiliza las dimensiones para asignar las claves a cada venta.
5. **Implementar y procesar el modelo.** En `Bookstore_OLAP`, comprueba que el origen del modelo sea `Bookstore_DW` y que las credenciales de procesamiento tengan acceso de lectura. En las propiedades de implementación, selecciona la instancia tabular y la base de destino `Bookstore_OLAP`. Haz clic derecho en el proyecto y elige **Implementar**. Si incorporas nuevas ventas, ejecuta los paquetes ETL y vuelve a procesar el modelo para que las consultas reflejen los cambios.

## Cómo comprobar la carga

En el **motor de base de datos**, consulta la última versión procesada y la fecha de éxito de cada uno de los seis paquetes:

```sql
SELECT PipelineName, LastRowVersion, LastSuccessAt
FROM Bookstore_DW.dbo.ETLWatermark
ORDER BY PipelineName;
```

Para probar el **modelo OLAP** desde Excel, conéctate a **Analysis Services**, selecciona `Bookstore_OLAP` y crea una tabla dinámica. Coloca `DimDate[CalendarYear]` en **Filas** y las tres medidas en **Valores**. Así podrás ver los resultados por año y comparar el total general con los valores de prueba anteriores.
