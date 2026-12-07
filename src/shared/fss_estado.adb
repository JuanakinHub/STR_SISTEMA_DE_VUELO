with Ada.Real_Time; use Ada.Real_Time;
with devicesFSS_V1; use devicesFSS_V1;

package body FSS_Estado is

    protected body Cabeceo_Compartido is
        procedure Fijar (Valor : in Pitch_Samples_Type) is
        begin
            Cabeceo_Guardado := Valor;
        end Fijar;

        function Obtener return Pitch_Samples_Type is
        begin
            return Cabeceo_Guardado;
        end Obtener;
    end Cabeceo_Compartido;

    protected body Alabeo_Compartido is
        procedure Fijar (Valor : in Roll_Samples_Type) is
        begin
            Alabeo_Guardado := Valor;
        end Fijar;

        function Obtener return Roll_Samples_Type is
        begin
            return Alabeo_Guardado;
        end Obtener;
    end Alabeo_Compartido;

    protected body Control_Colision is
        procedure Iniciar_Maniobra (Fin : in Time) is
        begin
            Activa := True;
            Instante_Fin := Fin;
        end Iniciar_Maniobra;

        procedure Finalizar_Maniobra is
        begin
            Activa := False;
        end Finalizar_Maniobra;

        procedure Marcar_Alarma is
        begin
            Alarma_Realizada := True;
        end Marcar_Alarma;

        procedure Reiniciar_Alarma is
        begin
            Alarma_Realizada := False;
        end Reiniciar_Alarma;

        function Maniobra_Activa return Boolean is
        begin
            return Activa;
        end Maniobra_Activa;

        function Alarma_Emitida return Boolean is
        begin
            return Alarma_Realizada;
        end Alarma_Emitida;

        function Fin_Maniobra return Time is
        begin
            return Instante_Fin;
        end Fin_Maniobra;
    end Control_Colision;

    protected body Modo_Seleccionado is
        procedure Alternar is
        begin
            if Modo = Automatico then
                if Control_Colision.Maniobra_Activa then
                    Orden_Alabeo (0);
                    Alabeo_Compartido.Fijar (0);
                    Control_Colision.Finalizar_Maniobra;
                end if;
                Modo := Manual;
            else
                Zona_Anterior := 0;
                Modo := Automatico;
            end if;
        end Alternar;

        procedure Aplicar_Cabeceo
          (P : in out Pitch_Samples_Type; A : in Altitude_Samples_Type;
           Aplicada : out Boolean) is
            Zona : Integer range -1..1 := 0;
        begin
            Aplicada := False;

            if A <= 2000 then
                Zona := -1;
            elsif A >= 10000 then
                Zona := 1;
            end if;

            if (Zona = -1 and then P < 0)
              or else (Zona = 1 and then P > 0)
              or else (Zona /= 0 and then Zona /= Zona_Anterior)
            then
                P := 0;
            end if;

            Cabeceo_Compartido.Fijar (P);
            Zona_Anterior := Zona;

            if Modo = Automatico then
                Orden_Cabeceo (P);
                Aplicada := True;
            end if;
        end Aplicar_Cabeceo;

        procedure Aplicar_Alabeo_Piloto
          (R : in Roll_Samples_Type; Aplicada : out Boolean) is
        begin
            Aplicada := False;
            Alabeo_Compartido.Fijar (R);

            if Modo = Automatico and then not Control_Colision.Maniobra_Activa then
                Orden_Alabeo (R);
                Aplicada := True;
            end if;
        end Aplicar_Alabeo_Piloto;

        procedure Aplicar_Velocidad
          (V : in Speed_Samples_Type; Aplicada : out Boolean) is
        begin
            Aplicada := False;
            if Modo = Automatico then
                Orden_Velocidad (V);
                Aplicada := True;
            end if;
        end Aplicar_Velocidad;

        procedure Iniciar_Desvio (Aplicada : out Boolean; Instante : out Time) is
        begin
            Aplicada := False;
            Instante := Clock;
            if Modo = Automatico and then not Control_Colision.Maniobra_Activa then
                Orden_Alabeo (45);
                Instante := Clock;
                Control_Colision.Iniciar_Maniobra (Instante + Milliseconds (3000));
                Aplicada := True;
            end if;
        end Iniciar_Desvio;

        procedure Finalizar_Desvio
          (Aplicada : out Boolean; Duracion : out Time_Span) is
            Instante_Fin : Time;
        begin
            Aplicada := False;
            Duracion := Milliseconds (0);

            if Control_Colision.Maniobra_Activa
              and then Clock >= Control_Colision.Fin_Maniobra
            then
                Orden_Alabeo (0);
                Instante_Fin := Clock;
                Duracion := Instante_Fin -
                  (Control_Colision.Fin_Maniobra - Milliseconds (3000));
                Alabeo_Compartido.Fijar (0);
                Control_Colision.Finalizar_Maniobra;
                Aplicada := True;
            end if;
        end Finalizar_Desvio;

        procedure Leer_Ordenes
          (P : out Pitch_Samples_Type; R : out Roll_Samples_Type) is
        begin
            P := Cabeceo_Compartido.Obtener;
            R := Alabeo_Compartido.Obtener;
        end Leer_Ordenes;

        function Obtener return Modo_Tipo is
        begin
            return Modo;
        end Obtener;
    end Modo_Seleccionado;

    protected body Registro_Estado is
        procedure Actualizar_Posicion
          (Altitud : in Altitude_Samples_Type;
           Joystick : in Joystick_Samples_Type;
           Cabeceo : in Pitch_Samples_Type;
           Alabeo : in Roll_Samples_Type;
           Alabeo_Alto : in Boolean) is
        begin
            Datos.Altitud := Altitud;
            Datos.Joystick := Joystick;
            Datos.Cabeceo := Cabeceo;
            Datos.Alabeo := Alabeo;
            Datos.Alabeo_Alto := Alabeo_Alto;
        end Actualizar_Posicion;

        procedure Actualizar_Velocidad
          (Potencia : in Power_Samples_Type;
           Velocidad : in Speed_Samples_Type;
           Limitada : in Boolean) is
        begin
            Datos.Potencia := Potencia;
            Datos.Velocidad := Velocidad;
            Datos.Velocidad_Limitada := Limitada;
        end Actualizar_Velocidad;

        procedure Actualizar_Colision
          (Distancia : in Distance_Samples_Type;
           Alarma : in Boolean;
           Maniobra : in Boolean) is
        begin
            Datos.Distancia := Distancia;
            Datos.Alarma_Colision := Alarma;
            Datos.Maniobra_Desvio := Maniobra;
        end Actualizar_Colision;

        function Leer return Registro_Estado_Tipo is
            Resultado : Registro_Estado_Tipo := Datos;
            Vuelo : Estado_Vuelo_Tipo;
        begin
            Vuelo := Leer_Estado_Vuelo;
            Resultado.Altitud := Vuelo.Altitud;
            Resultado.Cabeceo := Vuelo.Cabeceo;
            Resultado.Alabeo := Vuelo.Alabeo;
            Resultado.Alabeo_Alto := abs Vuelo.Alabeo > 35;
            Resultado.Velocidad := Vuelo.Velocidad;
            Resultado.Velocidad_Limitada := Vuelo.Velocidad <= 300
              or else Vuelo.Velocidad >= 1000;
            Resultado.Maniobra_Desvio := Control_Colision.Maniobra_Activa;
            Resultado.Alarma_Colision := Control_Colision.Alarma_Emitida;
            return Resultado;
        end Leer;
    end Registro_Estado;

end FSS_Estado;