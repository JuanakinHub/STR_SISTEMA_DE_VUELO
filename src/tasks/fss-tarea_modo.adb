separate (FSS)
    task body Tarea_Modo is
    begin
        loop
            Manejador_Boton.Esperar_Pulsacion;

            Start_Activity ("Tarea_Modo");
            Modo_Seleccionado.Alternar;
            Finish_Activity ("Tarea_Modo");
        end loop;
    end Tarea_Modo;
