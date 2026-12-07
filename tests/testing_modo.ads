with Ada.Real_Time; use Ada.Real_Time;
with devicesFSS_V1; use devicesFSS_V1;

package Testing_modo is

    ---------------------------------------------------------------------
    -- ESCENARIO DE PRUEBA PARA Tarea_Modo (PROTOTIPO 5)
    --
    -- USO:
    --   1. En devicesfss_v1.adb cambiar
    --          with testing_display; use testing_display;
    --      por
    --          with testing_modo; use testing_modo;
    --   2. En button_interrupt.ads dejar los valores originales:
    --          Interr_1 = 3.0 s, Interr_2 = 3.5 s, Interr_3 = 5.0 s,
    --          Interr_4 = 99 s.
    --      Los instantes son ACUMULADOS desde Big_Bang, asi que el
    --      boton se pulsa en  t = 3.0 s,  t = 6.5 s  y  t = 11.5 s.
    --   3. make clean ; make ; tsim-erc32 main ; go
    --
    -- OJO: el boton NO se lee de PilotButton_Simulation. Las
    -- interrupciones las fuerza la tarea Button_interrupt.Interrupt con
    -- su tabla Interr_x. PilotButton_Simulation se rellena solo para que
    -- el escenario sea coherente, pero FSS no la usa.
    --
    -- MODO EN CADA TRAMO:
    --      0.0 - 3.0 s   AUTOMATICO  (arranca en Automatico, 6e)
    --      3.0 - 6.5 s   MANUAL      (1a pulsacion)
    --      6.5 - 11.5 s  AUTOMATICO  (2a pulsacion)
    --     11.5 - 20  s   MANUAL      (3a pulsacion)
    --
    -- ENTRADAS CONSTANTES (todo el escenario):
    --      Joystick (+10, 0)  -> cabeceo 10, alabeo 0
    --      Potencia 500       -> velocidad calculada 500*1.2 + 150 = 750
    --      Luz 700, piloto presente  -> umbrales normales (10 s / 5 s)
    --   Con cabeceo 10, Set_Aircraft_Pitch sube la altitud 20 m por
    --   llamada, y Tarea_Altitud llama 5 veces por segundo: 100 m/s,
    --   pero SOLO en modo automatico. La altitud es la prueba de que en
    --   manual no se actua sobre la aeronave.
    --
    -- TIEMPOS DE EJECUCION DE LOS DISPOSITIVOS (WCET)
    ---------------------------------------------------------------------

    WCET_Distance : constant Ada.Real_Time.Time_Span :=
        Ada.Real_Time.Milliseconds (12);
    WCET_Light : constant Ada.Real_Time.Time_Span :=
        Ada.Real_Time.Milliseconds (5);
    WCET_Joystick : constant Ada.Real_Time.Time_Span :=
        Ada.Real_Time.Milliseconds (5);
    WCET_PilotPresence : constant Ada.Real_Time.Time_Span :=
        Ada.Real_Time.Milliseconds (5);
    WCET_PilotButton : constant Ada.Real_Time.Time_Span :=
        Ada.Real_Time.Milliseconds (5);
    WCET_Power : constant Ada.Real_Time.Time_Span :=
        Ada.Real_Time.Milliseconds (4);
    WCET_Speed : constant Ada.Real_Time.Time_Span :=
        Ada.Real_Time.Milliseconds (7);
    WCET_Altitude : constant Ada.Real_Time.Time_Span :=
        Ada.Real_Time.Milliseconds (18);
    WCET_Pitch : constant Ada.Real_Time.Time_Span :=
        Ada.Real_Time.Milliseconds (20);
    WCET_Roll : constant Ada.Real_Time.Time_Span :=
        Ada.Real_Time.Milliseconds (18);
    WCET_Display : constant Ada.Real_Time.Time_Span :=
        Ada.Real_Time.Milliseconds (15);
    WCET_Alarm : constant Ada.Real_Time.Time_Span :=
        Ada.Real_Time.Milliseconds (5);

    ---------------------------------------------------------------------
    ------ DISTANCIA AL OBSTACULO
    -- 5555 = sin obstaculo; 1000 m con velocidad real 750-800 km/h -> TTC 4.5-4.8 s.
    cantidad_datos_Distancia : constant := 200;

    type Indice_Secuencia_Distancia is mod cantidad_datos_Distancia;

    type tipo_Secuencia_Distancia is
        array (Indice_Secuencia_Distancia) of Distance_Samples_Type;

    Distance_Simulation : tipo_Secuencia_Distancia :=  -- 1 muestra cada 100 ms.
            (
              5555,5555,5555,5555,5555,  5555,5555,5555,5555,5555,   -- 1s.
              5555,5555,5555,5555,5555,  5555,5555,5555,5555,5555,   -- 2s.
              5555,5555,5555,5555,5555,  5555,5555,5555,5555,5555,   -- 3s.
              5555,5555,5555,5555,5555,  5555,5555,5555,5555,5555,   -- 4s.
              1000,1000,1000,1000,1000,  1000,1000,1000,1000,1000,   -- 5s. ! obstaculo 1 (MANUAL) a 1000 m desde 4.0 s: solo alarma
              1000,1000,1000,1000,1000,  1000,1000,1000,1000,1000,   -- 6s.
              5555,5555,5555,5555,5555,  5555,5555,5555,5555,5555,   -- 7s.
              1000,1000,1000,1000,1000,  1000,1000,1000,1000,1000,   -- 8s. !! obstaculo 2 (AUTOMATICO) desde 7.0 s hasta 8.3 s: alarma + maniobra
              1000,1000,1000,5555,5555,  5555,5555,5555,5555,5555,   -- 9s.
              5555,5555,5555,5555,5555,  5555,5555,5555,5555,5555,   -- 10s.
              5555,5555,5555,5555,5555,  1000,1000,1000,1000,1000,   -- 11s. !!! obstaculo 3 (AUTO) desde 10.5 s hasta 12.4 s; a 11.5 s pasa a MANUAL: se cancela la maniobra
              1000,1000,1000,1000,1000,  1000,1000,1000,1000,1000,   -- 12s.
              1000,1000,1000,1000,1000,  5555,5555,5555,5555,5555,   -- 13s.
              5555,5555,5555,5555,5555,  1000,1000,1000,1000,1000,   -- 14s. !!!! obstaculo 4 (MANUAL) desde 13.5 s hasta 15.4 s: solo alarma
              1000,1000,1000,1000,1000,  1000,1000,1000,1000,1000,   -- 15s.
              1000,1000,1000,1000,1000,  5555,5555,5555,5555,5555,   -- 16s.
              5555,5555,5555,5555,5555,  5555,5555,5555,5555,5555,   -- 17s.
              5555,5555,5555,5555,5555,  5555,5555,5555,5555,5555,   -- 18s.
              5555,5555,5555,5555,5555,  5555,5555,5555,5555,5555,   -- 19s.
              5555,5555,5555,5555,5555,  5555,5555,5555,5555,5555);   -- 20s.

    ---------------------------------------------------------------------
    ------ INTENSIDAD DE LUZ
    -- Siempre 700 (>= 500): umbrales normales.
    cantidad_datos_Light : constant := 200;

    type Indice_Secuencia_Light is mod cantidad_datos_Light;

    type tipo_Secuencia_Light is
        array (Indice_Secuencia_Light) of Light_Samples_Type;

    Light_Intensity_Simulation : tipo_Secuencia_Light :=  -- 1 muestra cada 100 ms.
            (
               700, 700, 700, 700, 700,   700, 700, 700, 700, 700,   -- 1s.
               700, 700, 700, 700, 700,   700, 700, 700, 700, 700,   -- 2s.
               700, 700, 700, 700, 700,   700, 700, 700, 700, 700,   -- 3s.
               700, 700, 700, 700, 700,   700, 700, 700, 700, 700,   -- 4s.
               700, 700, 700, 700, 700,   700, 700, 700, 700, 700,   -- 5s.
               700, 700, 700, 700, 700,   700, 700, 700, 700, 700,   -- 6s.
               700, 700, 700, 700, 700,   700, 700, 700, 700, 700,   -- 7s.
               700, 700, 700, 700, 700,   700, 700, 700, 700, 700,   -- 8s.
               700, 700, 700, 700, 700,   700, 700, 700, 700, 700,   -- 9s.
               700, 700, 700, 700, 700,   700, 700, 700, 700, 700,   -- 10s.
               700, 700, 700, 700, 700,   700, 700, 700, 700, 700,   -- 11s.
               700, 700, 700, 700, 700,   700, 700, 700, 700, 700,   -- 12s.
               700, 700, 700, 700, 700,   700, 700, 700, 700, 700,   -- 13s.
               700, 700, 700, 700, 700,   700, 700, 700, 700, 700,   -- 14s.
               700, 700, 700, 700, 700,   700, 700, 700, 700, 700,   -- 15s.
               700, 700, 700, 700, 700,   700, 700, 700, 700, 700,   -- 16s.
               700, 700, 700, 700, 700,   700, 700, 700, 700, 700,   -- 17s.
               700, 700, 700, 700, 700,   700, 700, 700, 700, 700,   -- 18s.
               700, 700, 700, 700, 700,   700, 700, 700, 700, 700,   -- 19s.
               700, 700, 700, 700, 700,   700, 700, 700, 700, 700);   -- 20s.

    ---------------------------------------------------------------------
    ------ JOYSTICK
    -- Siempre (+10,+00): cabeceo 10 (sube 100 m/s en automatico), alabeo 0.
    cantidad_datos_Joystick : constant := 200;

    type Indice_Secuencia_Joystick is mod cantidad_datos_Joystick;

    type tipo_Secuencia_Joystick is
        array (Indice_Secuencia_Joystick) of Joystick_Samples_Type;

    Joystick_Simulation : tipo_Secuencia_Joystick :=  -- 1 muestra cada 100 ms.
            (
              (+10,+00),(+10,+00),(+10,+00),(+10,+00),(+10,+00),  (+10,+00),(+10,+00),(+10,+00),(+10,+00),(+10,+00),   -- 1s.
              (+10,+00),(+10,+00),(+10,+00),(+10,+00),(+10,+00),  (+10,+00),(+10,+00),(+10,+00),(+10,+00),(+10,+00),   -- 2s.
              (+10,+00),(+10,+00),(+10,+00),(+10,+00),(+10,+00),  (+10,+00),(+10,+00),(+10,+00),(+10,+00),(+10,+00),   -- 3s.
              (+10,+00),(+10,+00),(+10,+00),(+10,+00),(+10,+00),  (+10,+00),(+10,+00),(+10,+00),(+10,+00),(+10,+00),   -- 4s.
              (+10,+00),(+10,+00),(+10,+00),(+10,+00),(+10,+00),  (+10,+00),(+10,+00),(+10,+00),(+10,+00),(+10,+00),   -- 5s.
              (+10,+00),(+10,+00),(+10,+00),(+10,+00),(+10,+00),  (+10,+00),(+10,+00),(+10,+00),(+10,+00),(+10,+00),   -- 6s.
              (+10,+00),(+10,+00),(+10,+00),(+10,+00),(+10,+00),  (+10,+00),(+10,+00),(+10,+00),(+10,+00),(+10,+00),   -- 7s.
              (+10,+00),(+10,+00),(+10,+00),(+10,+00),(+10,+00),  (+10,+00),(+10,+00),(+10,+00),(+10,+00),(+10,+00),   -- 8s.
              (+10,+00),(+10,+00),(+10,+00),(+10,+00),(+10,+00),  (+10,+00),(+10,+00),(+10,+00),(+10,+00),(+10,+00),   -- 9s.
              (+10,+00),(+10,+00),(+10,+00),(+10,+00),(+10,+00),  (+10,+00),(+10,+00),(+10,+00),(+10,+00),(+10,+00),   -- 10s.
              (+10,+00),(+10,+00),(+10,+00),(+10,+00),(+10,+00),  (+10,+00),(+10,+00),(+10,+00),(+10,+00),(+10,+00),   -- 11s.
              (+10,+00),(+10,+00),(+10,+00),(+10,+00),(+10,+00),  (+10,+00),(+10,+00),(+10,+00),(+10,+00),(+10,+00),   -- 12s.
              (+10,+00),(+10,+00),(+10,+00),(+10,+00),(+10,+00),  (+10,+00),(+10,+00),(+10,+00),(+10,+00),(+10,+00),   -- 13s.
              (+10,+00),(+10,+00),(+10,+00),(+10,+00),(+10,+00),  (+10,+00),(+10,+00),(+10,+00),(+10,+00),(+10,+00),   -- 14s.
              (+10,+00),(+10,+00),(+10,+00),(+10,+00),(+10,+00),  (+10,+00),(+10,+00),(+10,+00),(+10,+00),(+10,+00),   -- 15s.
              (+10,+00),(+10,+00),(+10,+00),(+10,+00),(+10,+00),  (+10,+00),(+10,+00),(+10,+00),(+10,+00),(+10,+00),   -- 16s.
              (+10,+00),(+10,+00),(+10,+00),(+10,+00),(+10,+00),  (+10,+00),(+10,+00),(+10,+00),(+10,+00),(+10,+00),   -- 17s.
              (+10,+00),(+10,+00),(+10,+00),(+10,+00),(+10,+00),  (+10,+00),(+10,+00),(+10,+00),(+10,+00),(+10,+00),   -- 18s.
              (+10,+00),(+10,+00),(+10,+00),(+10,+00),(+10,+00),  (+10,+00),(+10,+00),(+10,+00),(+10,+00),(+10,+00),   -- 19s.
              (+10,+00),(+10,+00),(+10,+00),(+10,+00),(+10,+00),  (+10,+00),(+10,+00),(+10,+00),(+10,+00),(+10,+00));   -- 20s.

    ---------------------------------------------------------------------
    ------ POTENCIA DEL PILOTO
    -- Siempre 500 -> velocidad 500*1.2 + 150 = 750.
    cantidad_datos_Power : constant := 200;

    type Indice_Secuencia_Power is mod cantidad_datos_Power;

    type tipo_Secuencia_Power is
        array (Indice_Secuencia_Power) of Power_Samples_Type;

    Power_Simulation : tipo_Secuencia_Power :=  -- 1 muestra cada 100 ms.
            (
               500, 500, 500, 500, 500,   500, 500, 500, 500, 500,   -- 1s.
               500, 500, 500, 500, 500,   500, 500, 500, 500, 500,   -- 2s.
               500, 500, 500, 500, 500,   500, 500, 500, 500, 500,   -- 3s.
               500, 500, 500, 500, 500,   500, 500, 500, 500, 500,   -- 4s.
               500, 500, 500, 500, 500,   500, 500, 500, 500, 500,   -- 5s.
               500, 500, 500, 500, 500,   500, 500, 500, 500, 500,   -- 6s.
               500, 500, 500, 500, 500,   500, 500, 500, 500, 500,   -- 7s.
               500, 500, 500, 500, 500,   500, 500, 500, 500, 500,   -- 8s.
               500, 500, 500, 500, 500,   500, 500, 500, 500, 500,   -- 9s.
               500, 500, 500, 500, 500,   500, 500, 500, 500, 500,   -- 10s.
               500, 500, 500, 500, 500,   500, 500, 500, 500, 500,   -- 11s.
               500, 500, 500, 500, 500,   500, 500, 500, 500, 500,   -- 12s.
               500, 500, 500, 500, 500,   500, 500, 500, 500, 500,   -- 13s.
               500, 500, 500, 500, 500,   500, 500, 500, 500, 500,   -- 14s.
               500, 500, 500, 500, 500,   500, 500, 500, 500, 500,   -- 15s.
               500, 500, 500, 500, 500,   500, 500, 500, 500, 500,   -- 16s.
               500, 500, 500, 500, 500,   500, 500, 500, 500, 500,   -- 17s.
               500, 500, 500, 500, 500,   500, 500, 500, 500, 500,   -- 18s.
               500, 500, 500, 500, 500,   500, 500, 500, 500, 500,   -- 19s.
               500, 500, 500, 500, 500,   500, 500, 500, 500, 500);   -- 20s.

    ---------------------------------------------------------------------
    ------ PRESENCIA DEL PILOTO
    -- Piloto siempre presente.
    cantidad_datos_PilotPresence : constant := 200;

    type Indice_Secuencia_PilotPresence is mod cantidad_datos_PilotPresence;

    type tipo_Secuencia_PilotPresence is
        array (Indice_Secuencia_PilotPresence) of PilotPresence_Samples_Type;

    PilotPresence_Simulation : tipo_Secuencia_PilotPresence :=  -- 1 muestra cada 100 ms.
            (
              1,1,1,1,1,  1,1,1,1,1,   -- 1s.
              1,1,1,1,1,  1,1,1,1,1,   -- 2s.
              1,1,1,1,1,  1,1,1,1,1,   -- 3s.
              1,1,1,1,1,  1,1,1,1,1,   -- 4s.
              1,1,1,1,1,  1,1,1,1,1,   -- 5s.
              1,1,1,1,1,  1,1,1,1,1,   -- 6s.
              1,1,1,1,1,  1,1,1,1,1,   -- 7s.
              1,1,1,1,1,  1,1,1,1,1,   -- 8s.
              1,1,1,1,1,  1,1,1,1,1,   -- 9s.
              1,1,1,1,1,  1,1,1,1,1,   -- 10s.
              1,1,1,1,1,  1,1,1,1,1,   -- 11s.
              1,1,1,1,1,  1,1,1,1,1,   -- 12s.
              1,1,1,1,1,  1,1,1,1,1,   -- 13s.
              1,1,1,1,1,  1,1,1,1,1,   -- 14s.
              1,1,1,1,1,  1,1,1,1,1,   -- 15s.
              1,1,1,1,1,  1,1,1,1,1,   -- 16s.
              1,1,1,1,1,  1,1,1,1,1,   -- 17s.
              1,1,1,1,1,  1,1,1,1,1,   -- 18s.
              1,1,1,1,1,  1,1,1,1,1,   -- 19s.
              1,1,1,1,1,  1,1,1,1,1);   -- 20s.

    ---------------------------------------------------------------------
    ------ BOTON DEL PILOTO
    -- Solo informativo: FSS usa la interrupcion externa 2, no esta tabla.
    cantidad_datos_PilotButton : constant := 200;

    type Indice_Secuencia_PilotButton is mod cantidad_datos_PilotButton;

    type tipo_Secuencia_PilotButton is
        array (Indice_Secuencia_PilotButton) of PilotButton_Samples_Type;

    PilotButton_Simulation : tipo_Secuencia_PilotButton :=  -- 1 muestra cada 100 ms.
            (
              0,0,0,0,0,  0,0,0,0,0,   -- 1s.
              0,0,0,0,0,  0,0,0,0,0,   -- 2s.
              0,0,0,0,0,  0,0,0,0,0,   -- 3s.
              1,1,1,0,0,  0,0,0,0,0,   -- 4s. pulsacion 1 (3.0 s)
              0,0,0,0,0,  0,0,0,0,0,   -- 5s.
              0,0,0,0,0,  0,0,0,0,0,   -- 6s.
              0,0,0,0,0,  1,1,1,0,0,   -- 7s. pulsacion 2 (6.5 s)
              0,0,0,0,0,  0,0,0,0,0,   -- 8s.
              0,0,0,0,0,  0,0,0,0,0,   -- 9s.
              0,0,0,0,0,  0,0,0,0,0,   -- 10s.
              0,0,0,0,0,  0,0,0,0,0,   -- 11s.
              0,0,0,0,0,  1,1,1,0,0,   -- 12s. pulsacion 3 (11.5 s)
              0,0,0,0,0,  0,0,0,0,0,   -- 13s.
              0,0,0,0,0,  0,0,0,0,0,   -- 14s.
              0,0,0,0,0,  0,0,0,0,0,   -- 15s.
              0,0,0,0,0,  0,0,0,0,0,   -- 16s.
              0,0,0,0,0,  0,0,0,0,0,   -- 17s.
              0,0,0,0,0,  0,0,0,0,0,   -- 18s.
              0,0,0,0,0,  0,0,0,0,0,   -- 19s.
              0,0,0,0,0,  0,0,0,0,0);   -- 20s.

end Testing_modo;
