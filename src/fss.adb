with Kernel.Serial_Output; use Kernel.Serial_Output;
with Ada.Real_Time; use Ada.Real_Time;
with System; use System;
with Ada.Interrupts.Names;
with Tools; use Tools;
with devicesFSS_V1; use devicesFSS_V1;
with Button_interrupt;
with FSS_Estado; use FSS_Estado;
pragma Elaborate_All (FSS_Estado);

package body fss is

    ------------------------------------------------------------------
    -- Loop Principal
    ------------------------------------------------------------------

    procedure Background is
    begin
        loop
            null;
        end loop;
    end Background;

    ------------------------------------------------------------------
    -- Boton
    ------------------------------------------------------------------

    protected Manejador_Boton is
        pragma Interrupt_Priority
          (Button_interrupt.Priority_Of_External_Interrupts_2);
        entry Esperar_Pulsacion;

        procedure Pulsacion;
        pragma Interrupt_Handler (Pulsacion);
        pragma Attach_Handler
          (Pulsacion, Ada.Interrupts.Names.External_Interrupt_2);
    private
        Pendiente : Boolean := False;
        Pulsaciones_Pendientes : Natural := 0;
    end Manejador_Boton;

    protected body Manejador_Boton is

        procedure Pulsacion is
        begin
            if Pulsaciones_Pendientes < Natural'Last then
                Pulsaciones_Pendientes := Pulsaciones_Pendientes + 1;
            end if;
            Pendiente := True;
        end Pulsacion;

        entry Esperar_Pulsacion when Pendiente is
        begin
            Pulsaciones_Pendientes := Pulsaciones_Pendientes - 1;
            Pendiente := Pulsaciones_Pendientes > 0;
        end Esperar_Pulsacion;

    end Manejador_Boton;

    ------------------------------------------------------------------
    -- Declaracion de tareas
    ------------------------------------------------------------------

    task Tarea_Altitud is
        pragma Priority (15);
    end Tarea_Altitud;

    task Tarea_Velocidad is
        pragma Priority (10);
    end Tarea_Velocidad;

    task Tarea_Colision is
        pragma Priority (20);
    end Tarea_Colision;

    task Tarea_Modo is
        pragma Priority (21);
    end Tarea_Modo;

    task Tarea_Display is
        pragma Priority (5);
    end Tarea_Display;

    task body Tarea_Altitud is separate;
    task body Tarea_Velocidad is separate;
    task body Tarea_Colision is separate;
    task body Tarea_Modo is separate;
    task body Tarea_Display is separate;

end fss;
