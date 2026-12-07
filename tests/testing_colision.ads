with Ada.Real_Time; use Ada.Real_Time;
with devicesFSS_V1; use devicesFSS_V1;

package Testing_colision is

    ---------------------------------------------------------------------
    -- TIEMPOS DE EJECUCION DE LOS DISPOSITIVOS (WCET)
    ---------------------------------------------------------------------

    -- Confirmar el WCET de Read_Distance con el mapa de procesos oficial.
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
    -- 300 muestras.
    -- Cada muestra representa 100 ms.
    -- Duracion total: 30 segundos.
    --
    -- Velocidad de referencia: 300 km/h.
    --
    -- TTC = Distancia (m) * 3.6 / Velocidad (km/h).
    --
    -- Escenarios:
    --
    --  0-2,9 s:
    --      5555 m: no hay obstaculo.
    --
    --  3-5,9 s:
    --      1200 m: TTC = 14,4 s.
    --      Condiciones normales: no debe haber alarma ni maniobra.
    --
    --  6-8,9 s:
    --      800 m: TTC = 9,6 s.
    --      Condiciones normales: alarma, sin maniobra.
    --
    --  9-12,9 s:
    --      400 m: TTC = 4,8 s.
    --      Condiciones normales: alarma y maniobra.
    --      Se deja tiempo para completar los 3 segundos de alabeo.
    --
    -- 13-15,9 s:
    --      5555 m: no hay obstaculo.
    --
    -- 16-18,9 s:
    --      1200 m: TTC de referencia = 14,4 s.
    --      Baja visibilidad: debe activarse la alarma.
    --
    -- 19-22,9 s:
    --      800 m: TTC de referencia = 9,6 s.
    --      Baja visibilidad: alarma y maniobra.
    --
    -- 23-25,9 s:
    --      5555 m: no hay obstaculo.
    --
    -- 26-28,9 s:
    --      800 m: TTC de referencia = 9,6 s.
    --      Piloto ausente: alarma y maniobra.
    --
    -- 29-29,9 s:
    --      5555 m: no hay obstaculo.
    ---------------------------------------------------------------------

    cantidad_datos_Distancia : constant := 300;

    type Indice_Secuencia_Distancia is
        mod cantidad_datos_Distancia;

    type tipo_Secuencia_Distancia is
        array (Indice_Secuencia_Distancia)
        of Distance_Samples_Type;

    Distance_Simulation : tipo_Secuencia_Distancia :=
        (0 .. 29    => 5555,

         30 .. 59   => 1200,
         60 .. 89   => 800,
         90 .. 129  => 400,

         130 .. 159 => 5555,

         160 .. 189 => 1200,
         190 .. 229 => 800,

         230 .. 259 => 5555,

         260 .. 289 => 800,

         290 .. 299 => 5555);


    ---------------------------------------------------------------------
    -- INTENSIDAD DE LUZ
    --
    -- 700: buena visibilidad.
    -- 400: visibilidad reducida.
    --
    -- La baja visibilidad se activa durante los escenarios de prueba
    -- correspondientes, con el piloto presente.
    ---------------------------------------------------------------------

    cantidad_datos_Light : constant := 300;

    type Indice_Secuencia_Light is
        mod cantidad_datos_Light;

    type tipo_Secuencia_Light is
        array (Indice_Secuencia_Light)
        of Light_Samples_Type;

    Light_Intensity_Simulation : tipo_Secuencia_Light :=
        (0 .. 159   => 700,

         160 .. 229 => 400,

         230 .. 299 => 700);


    ---------------------------------------------------------------------
    -- JOYSTICK
    --
    -- Se mantiene neutral para evitar que las ordenes del piloto
    -- modifiquen el cabeceo y el alabeo durante las pruebas.
    --
    -- La maniobra automatica de colision sigue aplicando +45 grados.
    ---------------------------------------------------------------------

    cantidad_datos_Joystick : constant := 300;

    type Indice_Secuencia_Joystick is
        mod cantidad_datos_Joystick;

    type tipo_Secuencia_Joystick is
        array (Indice_Secuencia_Joystick)
        of Joystick_Samples_Type;

    Joystick_Simulation : tipo_Secuencia_Joystick :=
        (others => (x => 0, y => 0));


    ---------------------------------------------------------------------
    -- POTENCIA
    --
    -- Potencia cero.
    -- La tarea de velocidad limita el resultado al minimo de 300 km/h.
    --
    -- IMPORTANTE:
    -- El incremento por alabeo durante la maniobra puede elevar la
    -- velocidad por encima de 300 km/h.
    ---------------------------------------------------------------------

    cantidad_datos_Power : constant := 300;

    type Indice_Secuencia_Power is
        mod cantidad_datos_Power;

    type tipo_Secuencia_Power is
        array (Indice_Secuencia_Power)
        of Power_Samples_Type;

    Power_Simulation : tipo_Secuencia_Power :=
        (others => 0);


    ---------------------------------------------------------------------
    -- PRESENCIA DEL PILOTO
    --
    -- 1: piloto presente.
    -- 0: piloto ausente.
    --
    -- La ausencia del piloto se prueba independientemente de la
    -- baja visibilidad.
    ---------------------------------------------------------------------

    cantidad_datos_PilotPresence : constant := 300;

    type Indice_Secuencia_PilotPresence is
        mod cantidad_datos_PilotPresence;

    type tipo_Secuencia_PilotPresence is
        array (Indice_Secuencia_PilotPresence)
        of PilotPresence_Samples_Type;

    PilotPresence_Simulation : tipo_Secuencia_PilotPresence :=
        (0 .. 259   => 1,

         260 .. 289 => 0,

         290 .. 299 => 1);


    ---------------------------------------------------------------------
    -- BOTON DEL PILOTO
    --
    -- 0: boton sin pulsar.
    -- 1: boton pulsado.
    --
    -- Se conservan las pulsaciones originales y se amplian las
    -- muestras restantes hasta completar los 300 datos.
    ---------------------------------------------------------------------

    cantidad_datos_PilotButton : constant := 300;

    type Indice_Secuencia_PilotButton is
        mod cantidad_datos_PilotButton;

    type tipo_Secuencia_PilotButton is
        array (Indice_Secuencia_PilotButton)
        of PilotButton_Samples_Type;

    PilotButton_Simulation : tipo_Secuencia_PilotButton :=
        (0 .. 14     => 0,
         15 .. 17    => 1,
         18 .. 43    => 0,
         44 .. 47    => 1,
         48 .. 114   => 0,
         115 .. 119  => 1,
         120 .. 299  => 0);

end Testing_colision;

