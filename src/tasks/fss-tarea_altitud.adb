separate (FSS)
    task body Tarea_Altitud is

        Proximo_Inicio : Time := Clock;

        Joystick_Actual : Joystick_Samples_Type :=
          (x => 0, y => 0);

        Altitud_Actual : Altitude_Samples_Type :=
          Initial_Altitude;

        Cabeceo_Objetivo : Pitch_Samples_Type := 0;
        Alabeo_Objetivo : Roll_Samples_Type := 0;
        Alabeo_Aplicado : Roll_Samples_Type := 0;

        Aplicada : Boolean;
        Vuelo : Estado_Vuelo_Tipo;

    begin
        loop
            Start_Activity ("Tarea_Altitud");

            Read_Joystick (Joystick_Actual);
            Altitud_Actual := Read_Altitude;

            Cabeceo_Objetivo :=
              Pitch_Samples_Type (Joystick_Actual (x));

            if abs Cabeceo_Objetivo <= 3 then
                Cabeceo_Objetivo := 0;
            elsif Cabeceo_Objetivo > 30 then
                Cabeceo_Objetivo := 30;
            elsif Cabeceo_Objetivo < -30 then
                Cabeceo_Objetivo := -30;
            end if;

            if Altitud_Actual <= 2000
              and then Cabeceo_Objetivo < 0
            then
                Cabeceo_Objetivo := 0;
            end if;

            if Altitud_Actual >= 10000
              and then Cabeceo_Objetivo > 0
            then
                Cabeceo_Objetivo := 0;
            end if;

            Alabeo_Objetivo :=
              Roll_Samples_Type (Joystick_Actual (y));

            if abs Alabeo_Objetivo <= 3 then
                Alabeo_Objetivo := 0;
            elsif Alabeo_Objetivo > 45 then
                Alabeo_Objetivo := 45;
            elsif Alabeo_Objetivo < -45 then
                Alabeo_Objetivo := -45;
            end if;

            Modo_Seleccionado.Aplicar_Cabeceo
              (Cabeceo_Objetivo, Altitud_Actual, Aplicada);
            if Aplicada then
                Coste_Cabeceo (Cabeceo_Objetivo);
            end if;

            Modo_Seleccionado.Aplicar_Alabeo_Piloto
              (Alabeo_Objetivo, Aplicada);
            if Aplicada then
                Coste_Alabeo;
            end if;

            Vuelo := Leer_Estado_Vuelo;
            Altitud_Actual := Vuelo.Altitud;
            Alabeo_Aplicado := Vuelo.Alabeo;

            -- Indicador luminoso de altitud
            if Altitud_Actual < 2500
              or else Altitud_Actual > 9500
            then
                Light_1 (On);
            else
                Light_1 (Off);
            end if;

            Registro_Estado.Actualizar_Posicion
              (Altitud => Altitud_Actual,
               Joystick => Joystick_Actual,
               Cabeceo => Vuelo.Cabeceo,
               Alabeo => Alabeo_Aplicado,
               Alabeo_Alto => (abs Alabeo_Aplicado > 35));

            Finish_Activity ("Tarea_Altitud");

            Proximo_Inicio :=
              Proximo_Inicio + Milliseconds (200);

            delay until Proximo_Inicio;
        end loop;
    end Tarea_Altitud;
