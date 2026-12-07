separate (FSS)
    task body Tarea_Colision is

        Siguiente_Instante : Time := Clock;
        Intervalo : constant Time_Span := Milliseconds (250);
        Instante_Despertar : Time;
        Instante_Activacion : Time;
        Instante_Orden : Time;
        Duracion_Desvio : Time_Span := Milliseconds (0);
        Duracion_Pendiente : Boolean := False;

        Distancia_Obstaculo : Distance_Samples_Type := 0;
        Velocidad_Actual : Speed_Samples_Type := 0;
        Asiento_Piloto : PilotPresence_Samples_Type := 0;
        Intensidad_Luz : Light_Samples_Type := 0;

        Distancia_Escalada : Integer;
        Velocidad_Escalada : Integer;
        Riesgo_Aviso : Boolean;
        Riesgo_Maniobra : Boolean;
        Aplicada : Boolean;
        Alarma_Previa : Boolean;

        procedure Comprobar_Fin is
            Finalizada : Boolean;
            Duracion : Time_Span;
        begin
            Modo_Seleccionado.Finalizar_Desvio (Finalizada, Duracion);
            if Finalizada then
                Duracion_Desvio := Duracion;
                Duracion_Pendiente := True;
                Coste_Alabeo;
            end if;
        end Comprobar_Fin;

    begin
        loop
            Instante_Despertar := Siguiente_Instante;
            if Control_Colision.Maniobra_Activa then
                if Control_Colision.Fin_Maniobra < Instante_Despertar then
                    Instante_Despertar := Control_Colision.Fin_Maniobra;
                end if;
            end if;

            delay until Instante_Despertar;
            Comprobar_Fin;

            if Clock >= Siguiente_Instante then
                Instante_Activacion := Clock;
                Start_Activity ("Tarea_Colision");

                Read_Distance (Distancia_Obstaculo);
                Comprobar_Fin;
                Velocidad_Actual := Read_Speed;
                Comprobar_Fin;
                Read_Light_Intensity (Intensidad_Luz);
                Comprobar_Fin;
                Asiento_Piloto := Read_PilotPresence;
                Comprobar_Fin;

                Riesgo_Aviso := False;
                Riesgo_Maniobra := False;

                if Distancia_Obstaculo <= 5000 and then Velocidad_Actual > 0 then
                    Distancia_Escalada := Integer (Distancia_Obstaculo) * 36;
                    Velocidad_Escalada := Integer (Velocidad_Actual) * 10;

                    if Intensidad_Luz < 500 or else Asiento_Piloto = 0 then
                        Riesgo_Aviso := Distancia_Escalada <= Velocidad_Escalada * 15;
                        Riesgo_Maniobra := Distancia_Escalada <= Velocidad_Escalada * 10;
                    else
                        Riesgo_Aviso := Distancia_Escalada < Velocidad_Escalada * 10;
                        Riesgo_Maniobra := Distancia_Escalada < Velocidad_Escalada * 5;
                    end if;
                end if;

                if Riesgo_Maniobra then
                    Modo_Seleccionado.Iniciar_Desvio (Aplicada, Instante_Orden);
                    if Aplicada then
                        Print_a_String ("Desvio: respuesta (s) " &
                          Duration'Image (To_Duration (Instante_Orden - Instante_Activacion)));
                        if Instante_Orden - Instante_Activacion > Milliseconds (80) then
                            Print_a_String ("Desvio: plazo de 80 ms incumplido");
                        end if;
                        Coste_Alabeo;
                    end if;
                end if;

                Alarma_Previa := Control_Colision.Alarma_Emitida;
                if Riesgo_Aviso then
                    if not Alarma_Previa then
                        Control_Colision.Marcar_Alarma;
                        Alarm (4);
                    end if;
                else
                    Control_Colision.Reiniciar_Alarma;
                end if;

                Comprobar_Fin;

                Registro_Estado.Actualizar_Colision
                  (Distancia => Distancia_Obstaculo,
                   Alarma => Control_Colision.Alarma_Emitida,
                   Maniobra => Control_Colision.Maniobra_Activa);

                Finish_Activity ("Tarea_Colision");
                Siguiente_Instante := Siguiente_Instante + Intervalo;
            end if;

            if Duracion_Pendiente then
                Duracion_Pendiente := False;
                Print_a_String ("Desvio: duracion (s) " &
                  Duration'Image (To_Duration (Duracion_Desvio)));
            end if;
        end loop;
    end Tarea_Colision;