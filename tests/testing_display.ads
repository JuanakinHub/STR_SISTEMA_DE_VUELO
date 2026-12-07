with Ada.Real_Time; use Ada.Real_Time;
with devicesFSS_V1; use devicesFSS_V1;

package Testing_display is

    ---------------------------------------------------------------------
    -- ESCENARIO DE PRUEBA PARA Tarea_Display (PROTOTIPO 4)
    --
    -- USO: make run TEST=display (desde la raiz del proyecto).
    -- Escenario de 200 muestras, una cada 100 ms (20 s).
    --
    -- Tarea_Display se activa en t = 1, 2, 3 ... 19 s (Big_Bang + k s).
    -- El escenario esta dividido en 10 fases de 2 s. En el instante en
    -- que cambia la fase la tarea Display puede ver aun el estado
    -- anterior (las tareas de control tardan hasta 200-300 ms en
    -- propagar el cambio), asi que los valores esperados se comprueban
    -- en los instantes IMPARES (1 s despues del cambio de fase).
    --
    -- Datos que muestra el Display: Altitude, Pilot_Power, Speed,
    -- Joystick (Jx Jy), Pitch (Nx), Roll (Ny), Distance, y los MSSG.
    --
    --  t(s) fase            entrada                 esperado en Display
    --  ---- --------------  ----------------------  ----------------------------------------
    --   1   P0 neutral      Joy 0 0     Pot 500     Alt 8000  Vel 600  N 0 0   Dist 5555  sin MSSG
    --   3   P1 alabeo 36    Joy 0 36    Pot 500     Vel 700  N 0 36   MSSG alabeo > 35 (+100 por alabeo)
    --   5   P2 alabeo 70    Joy 0 70    Pot 500     Vel 700  N 0 45 (limitado a 45)  MSSG alabeo
    --   7   P3 zona muerta  Joy 3 -3     Pot 500     Vel 600  N 0 0   sin MSSG
    --   9   P4 ascenso      Joy 40 0    Pot 500     N 30 0 (limitado a 30)  Alt ~8300  Vel 750 (+150)
    --  11   P5 vel. limit.  Joy 20 0    Pot 900     N 20 0  Alt ~8800  Vel 1000  MSSG velocidad limitada
    --  13   P6 ascenso      Joy 40 0    Pot 200     N 30 0  Alt ~9300  Vel 390
    --  15   P7 alt > 9500   Joy 81 0    Pot 600     N 30 0  Alt ~9900  Vel 870  MSSG altitud > 9500
    --  17   P8 alt >= 10000 Joy 81 0    Pot 600     N 0 0 (se ignora el joystick)  Alt ~10000-10080
    --                       + obstaculo a 1500 m    Vel 720  Dist 1500  MSSG altitud + MSSG colision
    --                       (TTC = 7.5 s: alarma, sin maniobra)
    --  19   P9 maniobra     Joy 0 0     Pot 0       Vel 300 (limitada)  Dist 300  N 0 45 (maniobra)
    --                       + obstaculo a 300 m     5 MSSG a la vez: alabeo, altitud, velocidad,
    --                                               colision y maniobra  (peor caso de Tarea_Display:
    --                                               7 datos + 5 mensajes = 12 x 15 ms = 180 ms)
    --
    -- Las altitudes son aproximadas (+-60 m): dependen de cuantas
    -- activaciones de Tarea_Altitud (5 por segundo) han ocurrido.
    --
    -- No cubierto aqui: el mensaje "Altitud inferior a 2500 m". Desde
    -- 8000 m se tardan unos 18 s en bajar a 2500 m a -300 m/s, y no cabe
    -- junto al resto. Para probarlo, poner temporalmente
    -- Initial_Altitude := 2600 en devicesfss_v1.ads y Joystick (-40,0).
    ---------------------------------------------------------------------

    ---------------------------------------------------------------------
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
    -- DISTANCIA AL OBSTACULO
    --
    --   0 - 15,9 s : 5555 m  sin obstaculo
    --  16 - 17,9 s : 1500 m  TTC = 1500 * 3.6 / 720 = 7,5 s
    --                        -> alarma, sin maniobra
    --  18 - 19,9 s :  300 m  TTC < 5 s
    --                        -> maniobra de desvio (3 s: hasta ~21 s;
    --                           al dar la vuelta el escenario, 5555 m
    --                           de nuevo, la maniobra termina sola)
    ---------------------------------------------------------------------

    cantidad_datos_Distancia : constant := 200;

    type Indice_Secuencia_Distancia is
        mod cantidad_datos_Distancia;

    type tipo_Secuencia_Distancia is
        array (Indice_Secuencia_Distancia)
        of Distance_Samples_Type;

    Distance_Simulation : tipo_Secuencia_Distancia :=
        (0 .. 159   => 5555,
         160 .. 179 => 1500,
         180 .. 199 => 300);


    ---------------------------------------------------------------------
    -- INTENSIDAD DE LUZ
    --
    -- Visibilidad buena durante todo el test (los umbrales de
    -- visibilidad se prueban en el test de colision).
    ---------------------------------------------------------------------

    cantidad_datos_Light : constant := 200;

    type Indice_Secuencia_Light is
        mod cantidad_datos_Light;

    type tipo_Secuencia_Light is
        array (Indice_Secuencia_Light)
        of Light_Samples_Type;

    Light_Intensity_Simulation : tipo_Secuencia_Light :=
        (others => 700);


    ---------------------------------------------------------------------
    -- JOYSTICK  (x = cabeceo, y = alabeo)
    --
    --   0 -  1,9 s : (  0,  0)  neutral
    --   2 -  3,9 s : (  0, 36)  alabeo > 35 -> aviso
    --   4 -  5,9 s : (  0, 70)  se limita a 45
    --   6 -  7,9 s : (  3, -3)  zona muerta +-3
    --   8 -  9,9 s : ( 40,  0)  cabeceo limitado a 30 (+60 m cada 200 ms)
    --  10 - 11,9 s : ( 20,  0)  cabeceo 20 (+40 m cada 200 ms)
    --  12 - 13,9 s : ( 40,  0)  cabeceo 30
    --  14 - 17,9 s : ( 81,  0)  cabeceo 30 hasta 10000 m; a partir de
    --                           ahi se ignora el joystick (2I, 2J)
    --  18 - 19,9 s : (  0,  0)  neutral (solo actua la maniobra)
    ---------------------------------------------------------------------

    cantidad_datos_Joystick : constant := 200;

    type Indice_Secuencia_Joystick is
        mod cantidad_datos_Joystick;

    type tipo_Secuencia_Joystick is
        array (Indice_Secuencia_Joystick)
        of Joystick_Samples_Type;

    Joystick_Simulation : tipo_Secuencia_Joystick :=
        (0 .. 19    => (x => 0,  y => 0),
         20 .. 39   => (x => 0,  y => 36),
         40 .. 59   => (x => 0,  y => 70),
         60 .. 79   => (x => 3,  y => -3),
         80 .. 99   => (x => 40, y => 0),
         100 .. 119 => (x => 20, y => 0),
         120 .. 139 => (x => 40, y => 0),
         140 .. 179 => (x => 81, y => 0),
         180 .. 199 => (x => 0,  y => 0));


    ---------------------------------------------------------------------
    -- POTENCIA
    --
    -- Velocidad = Potencia * 1,2 + incremento (150 cabeceo, 100 alabeo,
    -- 200 ambos), limitada a 300..1000.
    --
    --   0 - 9,9 s  : 500  -> 600 km/h base
    --  10 - 11,9 s : 900  -> 1080 + 150 = 1230 -> limitada a 1000
    --  12 - 13,9 s : 200  -> 240 + 150 = 390
    --  14 - 17,9 s : 600  -> 720 (+150 mientras asciende)
    --  18 - 19,9 s :   0  -> 0 + 100 = 100 -> limitada a 300
    ---------------------------------------------------------------------

    cantidad_datos_Power : constant := 200;

    type Indice_Secuencia_Power is
        mod cantidad_datos_Power;

    type tipo_Secuencia_Power is
        array (Indice_Secuencia_Power)
        of Power_Samples_Type;

    Power_Simulation : tipo_Secuencia_Power :=
        (0 .. 99    => 500,
         100 .. 119 => 900,
         120 .. 139 => 200,
         140 .. 179 => 600,
         180 .. 199 => 0);


    ---------------------------------------------------------------------
    -- PRESENCIA DEL PILOTO: siempre presente
    ---------------------------------------------------------------------

    cantidad_datos_PilotPresence : constant := 200;

    type Indice_Secuencia_PilotPresence is
        mod cantidad_datos_PilotPresence;

    type tipo_Secuencia_PilotPresence is
        array (Indice_Secuencia_PilotPresence)
        of PilotPresence_Samples_Type;

    PilotPresence_Simulation : tipo_Secuencia_PilotPresence :=
        (others => 1);


    ---------------------------------------------------------------------
    -- BOTON DEL PILOTO: sin pulsar (el modo se prueba en el prototipo 5)
    ---------------------------------------------------------------------

    cantidad_datos_PilotButton : constant := 200;

    type Indice_Secuencia_PilotButton is
        mod cantidad_datos_PilotButton;

    type tipo_Secuencia_PilotButton is
        array (Indice_Secuencia_PilotButton)
        of PilotButton_Samples_Type;

    PilotButton_Simulation : tipo_Secuencia_PilotButton :=
        (others => 0);

end Testing_display;
