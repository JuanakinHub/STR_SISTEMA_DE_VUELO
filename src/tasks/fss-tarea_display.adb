separate (FSS)
    task body Tarea_Display is

        Siguiente_Instante : Time;
        Intervalo : constant Time_Span := Milliseconds (1000);

        Estado : Registro_Estado_Tipo;

    begin
        Siguiente_Instante := Big_Bang + Intervalo;

        loop
            Start_Activity ("Tarea_Display");

            Estado := Registro_Estado.Leer;

            -- Datos
            Display_Altitude (Estado.Altitud);
            Display_Pilot_Power (Estado.Potencia);
            Display_Speed (Estado.Velocidad);
            Display_Joystick (Estado.Joystick);       -- Jx, Jy
            Display_Pitch (Estado.Cabeceo);           -- Nx
            Display_Roll (Estado.Alabeo);             -- Ny
            Display_Distance (Estado.Distancia);

            -- Mensajes para el piloto
            if Estado.Alabeo_Alto then                -- 3E
                Display_Message ("Alabeo superior a 35 grados");
            end if;

            if Estado.Altitud < 2500 then             -- 2E
                Display_Message ("Altitud inferior a 2500 m");
            elsif Estado.Altitud > 9500 then          -- 2H
                Display_Message ("Altitud superior a 9500 m");
            end if;

            if Estado.Velocidad_Limitada then         -- 4C y 4D
                Display_Message ("Velocidad limitada");
            end if;

            if Estado.Alarma_Colision then            -- 5C
                Display_Message ("Peligro de colision con obstaculo");
            end if;

            if Estado.Maniobra_Desvio then            -- 5D
                Display_Message ("Maniobra de desvio en curso");
            end if;

            Finish_Activity ("Tarea_Display");

            delay until Siguiente_Instante;

            Siguiente_Instante := Siguiente_Instante + Intervalo;
        end loop;
    end Tarea_Display;
