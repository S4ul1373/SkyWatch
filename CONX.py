def synchronize_database(db_cursor, flight_state):
    """
    Inserta o actualiza los datos de UN vuelo en la BD.
    (Versión actualizada con correcciones)
    """
    try:
        # --- 1. Extraer y Transformar Datos ---
        icao24 = flight_state[0]
        callsign = flight_state[1].strip() if flight_state[1] else None
        origin_country = flight_state[2]
        last_contact = flight_state[4] # <-- Este es el epoch
        longitude = flight_state[5]
        latitude = flight_state[6]
        altitude_meters = flight_state[7] # Puede ser None
        on_ground = flight_state[8]
        velocity_mps = flight_state[9] # Puede ser None
        true_track = flight_state[10] # Puede ser None
        vertical_rate = flight_state[11] # <-- CORRECCIÓN: Dejar que sea None
        squawk = flight_state[14]
        
        # Datos interpretados (usando la función corregida)
        airline = get_airline_name(callsign)
        status_txt = get_flight_status(vertical_rate, on_ground)

        # --- 2. Lógica de Sincronización: Aeronave (UPSERT) ---
        # (Sin cambios, ya que 'callsign' no era la clave de conflicto)
        sql_upsert_aeronave = """
        INSERT INTO Aeronave (icao24, callsign, aerolinea, pais_origen, ultima_sincro)
        VALUES (%s, %s, %s, %s, %s)
        ON CONFLICT (icao24) DO UPDATE SET
            callsign = EXCLUDED.callsign,
            aerolinea = EXCLUDED.aerolinea,
            pais_origen = EXCLUDED.pais_origen,
            ultima_sincro = EXCLUDED.ultima_sincro;
        """
        timestamp_ahora = datetime.datetime.now(datetime.timezone.utc)
        
        db_cursor.execute(sql_upsert_aeronave, (
            icao24, callsign, airline, origin_country, timestamp_ahora
        ))

        # --- 3. Lógica de Sincronización: RastreoTiempoReal (INSERT) ---
        
        # CORRECCIÓN: Columna renombrada
        sql_insert_rastreo = """
        INSERT INTO RastreoTiempoReal (
            icao24, epoch_reportado, longitud, latitud, altitud_metros, 
            velocidad_mps, true_track, vertical_rate, squawk, en_tierra, estado_txt
        )
        VALUES (%s, %s, %s, %s, %s, %s, %s, %s, %s, %s, %s);
        """
        
        db_cursor.execute(sql_insert_rastreo, (
            icao24, last_contact, longitude, latitude, altitude_meters,
            velocity_mps, true_track, vertical_rate, squawk, on_ground, status_txt
        ))

    except Exception as e:
        print(f"[Error de BD] Falló la sincronización para {icao24}: {e}")
        raise
