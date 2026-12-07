

with Ada.Real_Time; use Ada.Real_Time;
with System; use System; 

with Pulsaciones_Activas;

package Button_interrupt is

    ---------------------------------------------------------------------
    ------ declaracion de procedimientos de acceso a DISPOSITIVOS E/S  --
    ---------------------------------------------------------------------

   Interr_1 : constant Time_Span := Pulsaciones_Activas.Interr_1;
   Interr_2 : constant Time_Span := Pulsaciones_Activas.Interr_2;
   Interr_3 : constant Time_Span := Pulsaciones_Activas.Interr_3;
   Interr_4 : constant Time_Span := Pulsaciones_Activas.Interr_4;
   Interr_5 : constant Time_Span := Pulsaciones_Activas.Interr_5;
   Interr_6 : constant Time_Span := Pulsaciones_Activas.Interr_6;
   Interr_7 : constant Time_Span := Pulsaciones_Activas.Interr_7;
   Interr_8 : constant Time_Span := Pulsaciones_Activas.Interr_8;
   Interr_9 : constant Time_Span := Pulsaciones_Activas.Interr_9;
   Interr_10 : constant Time_Span := Pulsaciones_Activas.Interr_10;


   --------------------------------------------------------------------------
   -- Tarea que fuerza la interrupcion externa 2 en los instantes indicados --
   --------------------------------------------------------------------------

   Priority_Of_External_Interrupts_2 : constant System.Interrupt_Priority
                                       := System.Interrupt_Priority'First + 9;

   task Interrupt is
      pragma Priority (Priority_Of_External_Interrupts_2);
   end Interrupt;


end Button_interrupt;



