import mariadb
import sys
import os
from datetime import datetime

# =====================================================================
# CONFIGURACIÓN DE LA BASE DE DATOS
# =====================================================================
CONFIG_BD = {
    "host": "localhost",
    "port": 3306,
    "user": "estudiante",
    "password": "clave123",
    "database": "instituto"
}

# =====================================================================
# FUNCIONES DE CONEXIÓN Y SISTEMA
# =====================================================================
def conectar_bd():
    """Establece la conexión con MariaDB y devuelve la conexión y su cursor."""
    try:
        conn = mariadb.connect(**CONFIG_BD)
        cursor = conn.cursor()
        return conn, cursor
    except mariadb.Error as e:
        print(f"\nError al conectar a MariaDB: {e}")
        print("Por favor, verifica que el servicio de MariaDB esté activo y los datos de conexión sean correctos.")
        sys.exit(1)

def limpiar_pantalla():
    os.system('clear' if os.name != 'nt' else 'cls')

def pausar():
    print("\n" + "=" * 40)
    input("Presiona [ENTER] para continuar...")


# =====================================================================
# FUNCIONES GENÉRICAS DE BASE DE DATOS (REQUERIDAS POR EL PROFESOR)
# =====================================================================
def obtener_columnas(cursor, tabla):
    """Obtiene de forma dinámica los nombres de las columnas y la llave primaria de la tabla."""
    cursor.execute(f"DESCRIBE {tabla}")
    estructura = cursor.fetchall()
    
    columnas = []
    llave_primaria = None
    
    for col in estructura:
        nombre_col = col[0]
        es_pk = col[3] == 'PRI'
        columnas.append(nombre_col)
        if es_pk:
            llave_primaria = nombre_col
            
    if not llave_primaria and columnas:
        llave_primaria = columnas[0]
        
    return columnas, llave_primaria

def listar(cursor, tabla):
    """Función genérica para listar cualquier tabla."""
    print(f"\n--- LISTA GENERAL DE {tabla.upper()} ---")
    columnas, _ = (cursor, tabla)
    
    query = f"SELECT * FROM {tabla}"
    try:
        cursor.execute(query)
        registros = cursor.fetchall()
        
        if not registros:
            print(f"No hay registros en la tabla {tabla}.")
            return

        cabecera = " | ".join([f"{col:<25}" for col in columnas])
        print(cabecera)
        print("-" * len(cabecera))
        
        for reg in registros:
            fila = " | ".join([f"{str(val):<25}" for val in reg])
            print(fila)
    except mariadb.Error as e:
        print(f"Error al listar la tabla {tabla}: {e}")

def buscar(cursor, tabla):
    """Función genérica para buscar en cualquier tabla."""
    print(f"\n--- BUSCAR EN {tabla.upper()} ---")
    columnas, pk = obtener_columnas(cursor, tabla)
    
    busqueda = input(f"Ingresa el valor a buscar (ej. campo {pk}): ").strip()
    if not busqueda:
        return

    segunda_columna = columnas[1] if len(columnas) > 1 else pk
    query = f"SELECT * FROM {tabla} WHERE {pk} = ? OR {segunda_columna} LIKE ?"
    
    try:
        cursor.execute(query, (busqueda, f"%{busqueda}%"))
        resultados = cursor.fetchall()

        if not resultados:
            print("No se encontraron registros con ese criterio.")
            return

        print(f"\nSe encontraron {len(resultados)} coincidencia(s):")
        for reg in resultados:
            detalles = ", ".join([f"{col}: {val}" for col, val in zip(columnas, reg)])
            print(f"-> {detalles}")
    except mariadb.Error as e:
        print(f"Error al buscar: {e}")

def agregar(cursor, conexion, tabla):
    """Función genérica para registrar datos en cualquier tabla."""
    print(f"\n--- AGREGAR NUEVO REGISTRO EN {tabla.upper()} ---")
    columnas, pk = obtener_columnas(cursor, tabla)
    
    valores = []
    for col in columnas:
        sugerencia = " (AAAA-MM-DD)" if "fecha" in col.lower() else ""
        val = input(f"{col}{sugerencia}: ").strip()
        
        if val == "":
            valores.append(None)
        else:
            if "fecha" in col.lower():
                try:
                    datetime.strptime(val, "%Y-%m-%d")
                except ValueError:
                    print("Error: Formato de fecha incorrecto. Debe ser AAAA-MM-DD.")
                    return
            valores.append(val)

    placeholders = ", ".join(["?"] * len(columnas))
    cols_str = ", ".join(columnas)
    query = f"INSERT INTO {tabla} ({cols_str}) VALUES ({placeholders})"
    
    try:
        cursor.execute(query, tuple(valores))
        conexion.commit()
        print(f"\nRegistro agregado con éxito en la tabla {tabla}.")
    except mariadb.Error as e:
        print(f"\nError al registrar: {e}")

def editar(cursor, conexion, tabla):
    """Función genérica para editar registros de cualquier tabla (Requerido por el Profesor)."""
    print(f"\n--- EDITAR EN {tabla.upper()} ---")
    columnas, pk = obtener_columnas(cursor, tabla)
    
    id_registro = input(f"Ingresa el identificador ({pk}) del registro a editar: ").strip().upper()
    
    cursor.execute(f"SELECT * FROM {tabla} WHERE {pk} = ?", (id_registro,))
    registro = cursor.fetchone()
    
    if not registro:
        print("Error: El registro no existe.")
        return

    print("\nRegistro actual encontrado. Deje el campo en blanco para no modificarlo:")
    valores_nuevos = []
    
    for col, val_actual in zip(columnas, registro):
        if col == pk:
            valores_nuevos.append(val_actual)
            continue
            
        sugerencia = " (AAAA-MM-DD)" if "fecha" in col.lower() else ""
        nuevo_val = input(f"Nuevo valor para {col} [{val_actual}]{sugerencia}: ").strip()
        
        if nuevo_val == "":
            valores_nuevos.append(val_actual)
        else:
            if "fecha" in col.lower():
                try:
                    datetime.strptime(nuevo_val, "%Y-%m-%d")
                except ValueError:
                    print("Error: Formato de fecha incorrecto. No se realizaron cambios.")
                    return
            valores_nuevos.append(nuevo_val)

    set_clause = ", ".join([f"{col} = ?" for col in columnas if col != pk])
    valores_update = [val for col, val in zip(columnas, valores_nuevos) if col != pk]
    valores_update.append(id_registro)

    query = f"UPDATE {tabla} SET {set_clause} WHERE {pk} = ?"
    
    try:
        cursor.execute(query, tuple(valores_update))
        conexion.commit()
        print("\nRegistro actualizado con éxito.")
    except mariadb.Error as e:
        print(f"\nError al actualizar: {e}")

def eliminar(cursor, conexion, tabla):
    """Función genérica para eliminar un registro de cualquier tabla."""
    print(f"\n--- ELIMINAR EN {tabla.upper()} ---")
    _, pk = obtener_columnas(cursor, tabla)
    
    id_registro = input(f"Ingresa el identificador ({pk}) del registro que deseas eliminar: ").strip().upper()
    
    cursor.execute(f"SELECT * FROM {tabla} WHERE {pk} = ?", (id_registro,))
    if not cursor.fetchone():
        print("Error: Registro no encontrado.")
        return

    confirmar = input(f"¿Estás seguro de que deseas eliminar el registro {id_registro} de {tabla}? (s/n): ").strip().lower()
    if confirmar != 's':
        print("Operación cancelada.")
        return

    query = f"DELETE FROM {tabla} WHERE {pk} = ?"
    try:
        cursor.execute(query, (id_registro,))
        conexion.commit()
        print(f"\nRegistro eliminado correctamente de la tabla {tabla}.")
    except mariadb.Error as e:
        print(f"\nError al eliminar: {e}. (Asegúrate de que no tenga datos dependientes en otras tablas).")


# =====================================================================
# MENÚS Y CONTROL DE FLUJO (PROCEDURAL)
# =====================================================================
def gestionar_tabla(cursor, conexion, nombre_tabla, tabla_bd):
    """Muestra el submenú de operaciones para la tabla seleccionada."""
    while True:
        limpiar_pantalla()
        print("==================================")
        print(f"   GESTIÓN DE {nombre_tabla.upper()}   ")
        print("==================================")
        print("1. Listar todo")
        print("2. Buscar registro")
        print("3. Agregar nuevo")
        print("4. Editar existente")
        print("5. Eliminar")
        print("q. Volver al menú principal")
        print("==================================")
        
        opcion = input("Seleccione una opción: ").strip().lower()

        if opcion == "1":
            listar(cursor, tabla_bd)
            pausar()
        elif opcion == "2":
            buscar(cursor, tabla_bd)
            pausar()
        elif opcion == "3":
            agregar(cursor, conexion, tabla_bd)
            pausar()
        elif opcion == "4":
            editar(cursor, conexion, tabla_bd)
            pausar()
        elif opcion == "5":
            eliminar(cursor, conexion, tabla_bd)
            pausar()
        elif opcion == "q":
            break
        else:
            print("\nError: Opción no válida, intente de nuevo.")
            pausar()

def iniciar_sistema():
    """Bucle principal de la aplicación."""
    conexion, cursor = conectar_bd()

    while True:
        limpiar_pantalla()
        print("==================================")
        print("   SISTEMA DE GESTIÓN ESCOLAR     ")
        print("==================================")
        print("1. Gestionar Alumnos")
        print("2. Gestionar Cursos")
        print("3. Gestionar Profesores")
        print("4. Gestionar Materias")
        print("5. Gestionar Matrículas")
        print("q. Salir del sistema")
        print("==================================")
        
        opcion = input("Seleccione una tabla para trabajar (1-5 o q): ").strip().lower()

        # Todas las tablas ahora son 100% funcionales mediante las funciones genéricas
        if opcion == "1":
            gestionar_tabla(cursor, conexion, "Alumnos", "alumnos")
        elif opcion == "2":
            gestionar_tabla(cursor, conexion, "Cursos", "cursos")
        elif opcion == "3":
            gestionar_tabla(cursor, conexion, "Profesores", "profesores")
        elif opcion == "4":
            gestionar_tabla(cursor, conexion, "Materias", "materias")
        elif opcion == "5":
            gestionar_tabla(cursor, conexion, "Matrículas", "matriculas")
        elif opcion == "q":
            limpiar_pantalla()
            print("\nHasta luego. Cerrando conexión con la base de datos...\n")
            cursor.close()
            conexion.close()
            break
        else:
            print("\nError: Opción no válida, intente de nuevo.")
            pausar()


# =====================================================================
# EJECUCIÓN DEL SCRIPT
# =====================================================================
if __name__ == "__main__":
    iniciar_sistema()

