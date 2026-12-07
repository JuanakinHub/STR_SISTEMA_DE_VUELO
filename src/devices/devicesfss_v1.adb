with Kernel.Serial_Output; use Kernel.Serial_Output;
with System; use System;
with tools; use tools;
with Testing_Activo; use Testing_Activo;

package body devicesFSS_V1 is

   --------------------------------------------------------------------------
   -- Procedures to access AIRCRAFT: OBSTACLE DISTANCE
   --------------------------------------------------------------------------

    protected Distance_Sensor is
      procedure Get_Distance (D: out Distance_Samples_Type);
    private
      i: Indice_Secuencia_Distancia := 1;
      Secuencia: tipo_Secuencia_Distancia := Distance_Simulation;
    end Distance_Sensor;

    --procedure Reading_Sensors (L: out Tipo_Registro)
    --    renames Sensores_Electrodos.Reading_Sensors;
    procedure Read_Distance (D: out Distance_Samples_Type) is
      begin
        Distance_Sensor.Get_Distance (D);
        Execution_Time (WCET_Distance);
      end Read_Distance;

    protected body Distance_Sensor is
      procedure Get_Distance (D: out Distance_Samples_Type)  is
      begin
         i := Indice_Secuencia_Distancia (Integer (To_Duration (Clock - Big_Bang) * 10) mod cantidad_datos_Distancia);
         D := Secuencia(i);
         --i := i + 1;

      end Get_Distance;
    end Distance_Sensor;   
    
   --------------------------------------------------------------------------
   -- Procedures to access AIRCRAFT: DAYLIGHT INTENSITY
   --------------------------------------------------------------------------

    protected Light_Sensor is
      procedure Get_Light (L: out Light_Samples_Type);
    private
      i: Indice_Secuencia_Light := 1;
      Secuencia: tipo_Secuencia_Light := Light_Intensity_Simulation;
    end Light_Sensor;

    --procedure Reading_Light (L: out Tipo_Registro)
    --    renames Light_Sensor.Get_Light;
    procedure Read_Light_Intensity (L: out Light_Samples_Type) is
      begin
        Light_Sensor.Get_Light (L);
        Execution_Time (WCET_Light);
      end Read_Light_Intensity;

    protected body Light_Sensor is
      procedure Get_Light (L: out Light_Samples_Type)  is
      begin
         i := Indice_Secuencia_Light (Integer (To_Duration (Clock - Big_Bang) * 10) mod cantidad_datos_Light);
         L := Secuencia(i);

      end Get_Light;
    end Light_Sensor;   
    
    
   ---------------------------------------------------------------------
   -- Procedures to access PILOT: JOYSTICK position  
   ---------------------------------------------------------------------

    protected Joystick is
       procedure Get_Joystick (J: out Joystick_Samples_Type);
    private
      i: Indice_Secuencia_Joystick := 1;
      Secuencia: tipo_Secuencia_Joystick := Joystick_Simulation;
    end Joystick;

    procedure Read_Joystick (J: out Joystick_Samples_Type) is
      begin
        Joystick.Get_Joystick (J);
        Execution_Time (WCET_Joystick);
      end Read_Joystick;

    protected body Joystick is
      procedure Get_Joystick (J: out Joystick_Samples_Type)  is
      begin
         i := Indice_Secuencia_Joystick (Integer (To_Duration (Clock - Big_Bang) * 10) mod cantidad_datos_Joystick);
         J := Secuencia(i);

      end Get_Joystick;

    end Joystick;
    
   --------------------------------------------------------------------------
   -- Procedures to access PILOT: ENGINE POWER 
   --------------------------------------------------------------------------

    protected Power_Sensor is
      procedure Get_Power (P: out Power_Samples_Type);
    private
      i: Indice_Secuencia_Power := 1;
      Secuencia: tipo_Secuencia_Power := Power_Simulation;
    end Power_Sensor;

    --procedure Reading_Power (L: out Tipo_Registro)
    --    renames Power_Sensor.Reading_Power;
    procedure Read_Power (P: out Power_Samples_Type) is
      begin
        Power_Sensor.Get_Power (P);
        Execution_Time (WCET_Power);
      end Read_Power;

    protected body Power_Sensor is
      procedure Get_Power (P: out Power_Samples_Type)  is
      begin
         i := Indice_Secuencia_Power (Integer (To_Duration (Clock - Big_Bang) * 10) mod cantidad_datos_Power);
         P := Secuencia(i);
         --i := i + 1;

      end Get_Power;
    end Power_Sensor;      


   --------------------------------------------------------------------------
   -- Procedures to access PILOT: PRESENCE 
   --------------------------------------------------------------------------

    protected PilotPresence_Sensor is
      function Get_PilotPresence return PilotPresence_Samples_Type;
    private
      -- i: Indice_Secuencia_PilotPresence := 1;
      Secuencia: tipo_Secuencia_PilotPresence := PilotPresence_Simulation;
    end PilotPresence_Sensor;

    function Read_PilotPresence return PilotPresence_Samples_Type is
      Valor : PilotPresence_Samples_Type;
      begin
        Valor := PilotPresence_Sensor.Get_PilotPresence;
        Execution_Time (WCET_PilotPresence);
        return Valor;
      end Read_PilotPresence;

    protected body PilotPresence_Sensor  is
      function Get_PilotPresence return PilotPresence_Samples_Type is
         i: Indice_Secuencia_PilotPresence := 1;
      begin
         i := Indice_Secuencia_PilotPresence (Integer (To_Duration (Clock - Big_Bang) * 10) mod cantidad_datos_PilotPresence);

         return (Secuencia(i)); 
      end Get_PilotPresence;
    end PilotPresence_Sensor;    
        
   --------------------------------------------------------------------------
   -- Procedures to access PILOT: BUTTON 
   --------------------------------------------------------------------------

    protected PilotButton_Sensor is
      function Get_PilotButton return PilotButton_Samples_Type;
    private
      -- i: Indice_Secuencia_PilotButton := 1;
      Secuencia: tipo_Secuencia_PilotButton := PilotButton_Simulation;
    end PilotButton_Sensor;

    function Read_PilotButton return PilotButton_Samples_Type is
      Valor : PilotButton_Samples_Type;
      begin
        Valor := PilotButton_Sensor.Get_PilotButton;
        Execution_Time (WCET_PilotButton);
        return Valor;
      end Read_PilotButton;

    protected body PilotButton_Sensor  is
      function Get_PilotButton return PilotButton_Samples_Type is
         i: Indice_Secuencia_PilotButton := 1;
      begin
         i := Indice_Secuencia_PilotButton (Integer (To_Duration (Clock - Big_Bang) * 10) mod cantidad_datos_PilotButton);

         return (Secuencia(i)); 
      end Get_PilotButton;
    end PilotButton_Sensor;     

   --------------------------------------------------------------------------
   -- Current state of the aircraft
   --------------------------------------------------------------------------
   
    protected Estado_Vuelo is
        pragma Priority (21);
        procedure Fijar_Cabeceo (P : in Pitch_Samples_Type);
        procedure Fijar_Alabeo (R : in Roll_Samples_Type);
        procedure Fijar_Velocidad (V : in Speed_Samples_Type);
        function Leer return Estado_Vuelo_Tipo;
    private
        Datos : Estado_Vuelo_Tipo := (Initial_Altitude, 0, 0, 0);
    end Estado_Vuelo;

    function Variacion_Altitud (P : Pitch_Samples_Type) return Integer is
    begin
        if P >= 30 then
            return 60;
        elsif P >= 15 then
            return 40;
        elsif P > 5 then
            return 20;
        elsif P <= -30 then
            return -60;
        elsif P <= -15 then
            return -40;
        elsif P < -5 then
            return -20;
        else
            return 0;
        end if;
    end Variacion_Altitud;

    protected body Estado_Vuelo is
        procedure Fijar_Cabeceo (P : in Pitch_Samples_Type) is
            A : Integer;
        begin
            Datos.Cabeceo := P;
            A := Integer (Datos.Altitud) + Variacion_Altitud (P);
            if A < 0 then
                A := 0;
            elsif A > Integer (Altitude_Samples_Type'Last) then
                A := Integer (Altitude_Samples_Type'Last);
            end if;
            Datos.Altitud := Altitude_Samples_Type (A);
        end Fijar_Cabeceo;

        procedure Fijar_Alabeo (R : in Roll_Samples_Type) is
        begin
            Datos.Alabeo := R;
        end Fijar_Alabeo;

        procedure Fijar_Velocidad (V : in Speed_Samples_Type) is
        begin
            Datos.Velocidad := V;
        end Fijar_Velocidad;

        function Leer return Estado_Vuelo_Tipo is
        begin
            return Datos;
        end Leer;
    end Estado_Vuelo;

    function Leer_Estado_Vuelo return Estado_Vuelo_Tipo is
    begin
        return Estado_Vuelo.Leer;
    end Leer_Estado_Vuelo;

    function Read_Altitude return Altitude_Samples_Type is
        Datos : Estado_Vuelo_Tipo;
    begin
        Datos := Estado_Vuelo.Leer;
        Execution_Time (WCET_Altitude);
        return Datos.Altitud;
    end Read_Altitude;

    function Read_Speed return Speed_Samples_Type is
        Datos : Estado_Vuelo_Tipo;
    begin
        Datos := Estado_Vuelo.Leer;
        Execution_Time (WCET_Speed);
        return Datos.Velocidad;
    end Read_Speed;

    function Read_Pitch return Pitch_Samples_Type is
        Datos : Estado_Vuelo_Tipo;
    begin
        Datos := Estado_Vuelo.Leer;
        Execution_Time (WCET_Pitch);
        return Datos.Cabeceo;
    end Read_Pitch;

    function Read_Roll return Roll_Samples_Type is
        Datos : Estado_Vuelo_Tipo;
    begin
        Datos := Estado_Vuelo.Leer;
        Execution_Time (WCET_Roll);
        return Datos.Alabeo;
    end Read_Roll;

    procedure Orden_Cabeceo (P : in Pitch_Samples_Type) is
    begin
        Estado_Vuelo.Fijar_Cabeceo (P);
    end Orden_Cabeceo;

    procedure Orden_Alabeo (R : in Roll_Samples_Type) is
    begin
        Estado_Vuelo.Fijar_Alabeo (R);
    end Orden_Alabeo;

    procedure Orden_Velocidad (V : in Speed_Samples_Type) is
    begin
        Estado_Vuelo.Fijar_Velocidad (V);
    end Orden_Velocidad;

    procedure Coste_Cabeceo (P : in Pitch_Samples_Type) is
    begin
        if Variacion_Altitud (P) /= 0 then
            Execution_Time (WCET_Altitude);
        end if;
        Execution_Time (WCET_Pitch);
    end Coste_Cabeceo;

    procedure Coste_Alabeo is
    begin
        Execution_Time (WCET_Roll);
    end Coste_Alabeo;

    procedure Coste_Velocidad is
    begin
        Execution_Time (WCET_Speed);
    end Coste_Velocidad;

    procedure Set_Aircraft_Pitch (P : in Pitch_Samples_Type) is
    begin
        Orden_Cabeceo (P);
        Coste_Cabeceo (P);
    end Set_Aircraft_Pitch;

    procedure Set_Aircraft_Roll (R : in Roll_Samples_Type) is
    begin
        Orden_Alabeo (R);
        Coste_Alabeo;
    end Set_Aircraft_Roll;

    procedure Set_Speed (P : in Speed_Samples_Type) is
    begin
        Orden_Velocidad (P);
        Coste_Velocidad;
    end Set_Speed;

---------------------------------------------------------------------
--     Cuerpo de los procedmientos y objetos para DISPOSITIVOS E/S 
---------------------------------------------------------------------

-----------------------------------------------------------------------------

procedure Light_1 (E: Light_States) is
begin
   Print_Chrono; 
   case E is
        when On  => Put ("%Light(1): ON");
        when Off => Put ("%L(1): off");
   end case;
   Execution_Time (WCET_Light);
end Light_1;

procedure Light_2 (E: Light_States) is
begin
   Print_Chrono; 
   case E is
        when On  => Put ("%Light(2): ON");
        when Off => Put ("%L(2): off");
   end case;
   Execution_Time (WCET_Light);
end Light_2;

-----------------------------------------------------------------------------
procedure Alarm (v: Volume) is 
    -- emite un sonido durante 0.3 segundos con volumne "v"
begin
  Print_Chrono; 
  
  if (v > 0) then
    Put ("%B");
    for i in 0..v loop
      Put ("EE");
    end loop ;  
    Put ("P");
    Put (Volume'Image(v));
  end if;
  Execution_Time (WCET_Alarm);
end Alarm;

  ---------------------------------------------------------------------
  ------ DISPLAY 
  
  procedure Display_Altitude (A: in Altitude_Samples_Type) is
  begin
   Print_Chrono; 
   Put ("..# ");
   Put ("Altitude: ");
   Print_an_Integer (Integer(A));
   Execution_Time (WCET_Display);
  end Display_Altitude;

  procedure Display_Speed (S: in Speed_Samples_Type) is
  begin
   Print_Chrono; 
   Put ("..# ");
   Put ("Speed: ");
   Print_an_Integer (Integer(S));
   Execution_Time (WCET_Display);
  end Display_Speed;
  
  procedure Display_Distance (D: in Distance_Samples_Type) is
  begin
   Print_Chrono; 
   Put ("..# ");
   Put ("Distance: ");
   Print_an_Integer (Integer(D));
   Execution_Time (WCET_Display);
  end Display_Distance;
      
  procedure Display_Pitch (P: in Pitch_Samples_Type) is
  begin
   Print_Chrono; 
   Put ("..# ");
   Put ("Pitch: ");
   Print_an_Integer (Integer(P));
   Execution_Time (WCET_Display);
  end Display_Pitch;
      
  procedure Display_Roll (R: in Roll_Samples_Type) is
  begin
   Print_Chrono; 
   Put ("..# ");
   Put ("Roll: ");
   Print_an_Integer (Integer(R));
   Execution_Time (WCET_Display);
  end Display_Roll;
      
  procedure Display_Light_Intensity (L: in Light_Samples_Type) is
  begin
   Print_Chrono; 
   Put ("..# ");
   Put ("Light_Intensity: ");
   Print_an_Integer (Integer(L));
   Execution_Time (WCET_Display);
  end Display_Light_Intensity;
    
  procedure Display_Pilot_Power (P: in Power_Samples_Type) is
  begin
   Print_Chrono; 
   Put ("..# ");
   Put ("Pilot_Power: ");
   Print_an_Integer (Integer(P));
   Execution_Time (WCET_Display);
  end Display_Pilot_Power;
      
  procedure Display_Joystick (J: in Joystick_Samples_Type) is
  begin
    Print_Chrono; 
    Put ("..# ");
    Put ("Joystick: ");
    for i in Joystick_Samples_Index loop
       Print_an_Integer (Integer(J(i)));
    end loop;
    Execution_Time (WCET_Display);
  end Display_Joystick;

  Procedure Display_Pilot_Presence (PP: in PilotPresence_Samples_Type) is      
  begin
    Print_Chrono; 
    Put ("..# ");
    Put ("Pilot ");
    if (PP = 1) then Put ("ok");
          else Put ("NOT PRESENT");
    end if;
    Execution_Time (WCET_Display);
  end Display_Pilot_Presence;    
    
  Procedure Display_Pilot_Button (PB: in PilotButton_Samples_Type) is 
  begin
    Print_Chrono;
    Put ("..# ");
    Put ("Button ");
    if (PB = 1) then Put ("ON");
          else Put ("OFF");
    end if;
    Execution_Time (WCET_Display);
  end Display_Pilot_Button; 
  
  Procedure Display_Message (M: in String) is 
  begin
    Print_Chrono;
    Put ("..# ");
    Put ("MSSG: ");
    Put (M);
    Execution_Time (WCET_Display);
  end Display_Message; 
  
  Procedure Display_Clear is 
  begin
    -- Print_Chrono;
    Put ("&");
    Execution_Time (WCET_Display);
  end Display_Clear; 
-----------------------------------------------------------------------------
procedure Display_Cronometro (Origen : Ada.Real_Time.Time; Hora: Ada.Real_Time.Time ) is
  type Crono is delta 0.1 range 0.0..100.0;
begin
  Print_Chrono;
  Put ("%Crono:");
  --Put (Duration'Image(To_Duration(Clock - Origen)));
  Put (Crono'Image(Crono(To_Duration(Hora - Origen))));
end Display_Cronometro;

---------------------------------------------------------------------------------------
begin
   null;
end devicesFSS_V1;


