with Ada.Real_Time; use Ada.Real_Time;
with devicesFSS_V1; use devicesFSS_V1;

package FSS_Estado is

    protected Cabeceo_Compartido is
        pragma Priority (21);
        procedure Fijar (Valor : in Pitch_Samples_Type);
        function Obtener return Pitch_Samples_Type;
    private
        Cabeceo_Guardado : Pitch_Samples_Type := 0;
    end Cabeceo_Compartido;

    protected Alabeo_Compartido is
        pragma Priority (21);
        procedure Fijar (Valor : in Roll_Samples_Type);
        function Obtener return Roll_Samples_Type;
    private
        Alabeo_Guardado : Roll_Samples_Type := 0;
    end Alabeo_Compartido;

    protected Control_Colision is
        pragma Priority (21);
        procedure Iniciar_Maniobra (Fin : in Time);
        procedure Finalizar_Maniobra;
        procedure Marcar_Alarma;
        procedure Reiniciar_Alarma;
        function Maniobra_Activa return Boolean;
        function Alarma_Emitida return Boolean;
        function Fin_Maniobra return Time;
    private
        Activa : Boolean := False;
        Alarma_Realizada : Boolean := False;
        Instante_Fin : Time := Clock;
    end Control_Colision;

    type Modo_Tipo is (Automatico, Manual);

    protected Modo_Seleccionado is
        pragma Priority (21);
        procedure Alternar;
        procedure Aplicar_Cabeceo
          (P : in out Pitch_Samples_Type; A : in Altitude_Samples_Type;
           Aplicada : out Boolean);
        procedure Aplicar_Alabeo_Piloto
          (R : in Roll_Samples_Type; Aplicada : out Boolean);
        procedure Aplicar_Velocidad
          (V : in Speed_Samples_Type; Aplicada : out Boolean);
        procedure Iniciar_Desvio (Aplicada : out Boolean; Instante : out Time);
        procedure Finalizar_Desvio
          (Aplicada : out Boolean; Duracion : out Time_Span);
        procedure Leer_Ordenes
          (P : out Pitch_Samples_Type; R : out Roll_Samples_Type);
        function Obtener return Modo_Tipo;
    private
        Modo : Modo_Tipo := Automatico;
        Zona_Anterior : Integer range -1..1 := 0;
    end Modo_Seleccionado;

    type Registro_Estado_Tipo is record
        Altitud : Altitude_Samples_Type := Initial_Altitude;
        Joystick : Joystick_Samples_Type := (x => 0, y => 0);
        Cabeceo : Pitch_Samples_Type := 0;
        Alabeo : Roll_Samples_Type := 0;
        Alabeo_Alto : Boolean := False;
        Potencia : Power_Samples_Type := 0;
        Velocidad : Speed_Samples_Type := 0;
        Velocidad_Limitada : Boolean := False;
        Distancia : Distance_Samples_Type := Distance_Samples_Type'Last;
        Alarma_Colision : Boolean := False;
        Maniobra_Desvio : Boolean := False;
    end record;

    protected Registro_Estado is
        pragma Priority (20);
        procedure Actualizar_Posicion
          (Altitud : in Altitude_Samples_Type;
           Joystick : in Joystick_Samples_Type;
           Cabeceo : in Pitch_Samples_Type;
           Alabeo : in Roll_Samples_Type;
           Alabeo_Alto : in Boolean);
        procedure Actualizar_Velocidad
          (Potencia : in Power_Samples_Type;
           Velocidad : in Speed_Samples_Type;
           Limitada : in Boolean);
        procedure Actualizar_Colision
          (Distancia : in Distance_Samples_Type;
           Alarma : in Boolean;
           Maniobra : in Boolean);
        function Leer return Registro_Estado_Tipo;
    private
        Datos : Registro_Estado_Tipo;
    end Registro_Estado;

end FSS_Estado;