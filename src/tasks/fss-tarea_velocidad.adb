separate (FSS)
    task body Tarea_Velocidad is

        Proximo_Inicio : Time := Clock;

        Potencia_Actual : Power_Samples_Type := 0;
        Orden_Cabeceo : Pitch_Samples_Type := 0;
        Orden_Alabeo : Roll_Samples_Type := 0;

        Velocidad_Calculada : Integer := 0;
        Incremento : Integer := 0;
        Limitada : Boolean := False;

        Aplicada : Boolean;
        Vuelo : Estado_Vuelo_Tipo;

    begin
        loop
            Start_Activity ("Tarea_Velocidad");

            Read_Power (Potencia_Actual);

            Modo_Seleccionado.Leer_Ordenes (Orden_Cabeceo, Orden_Alabeo);

            if Orden_Cabeceo > 0 and Orden_Alabeo /= 0 then
                Incremento := 200;
            elsif Orden_Cabeceo > 0 then
                Incremento := 150;
            elsif Orden_Alabeo /= 0 then
                Incremento := 100;
            else
                Incremento := 0;
            end if;

            Velocidad_Calculada :=
              Integer (Float (Potencia_Actual) * 1.2)
              + Incremento;

            Limitada := False;

            if Velocidad_Calculada >= 1000 then
                Velocidad_Calculada := 1000;
                Limitada := True;
            elsif Velocidad_Calculada <= 300 then
                Velocidad_Calculada := 300;
                Limitada := True;
            end if;

            Modo_Seleccionado.Aplicar_Velocidad
              (Speed_Samples_Type (Velocidad_Calculada), Aplicada);
            if Aplicada then
                Coste_Velocidad;
            end if;

            Vuelo := Leer_Estado_Vuelo;
            Limitada := Vuelo.Velocidad <= 300 or else Vuelo.Velocidad >= 1000;

            if Limitada then
                Light_2 (On);
            else
                Light_2 (Off);
            end if;

            Registro_Estado.Actualizar_Velocidad
              (Potencia => Potencia_Actual,
               Velocidad => Vuelo.Velocidad,
               Limitada => Limitada);

            Finish_Activity ("Tarea_Velocidad");

            Proximo_Inicio :=
              Proximo_Inicio + Milliseconds (300);

            delay until Proximo_Inicio;
        end loop;
    end Tarea_Velocidad;
