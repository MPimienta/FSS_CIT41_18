with Ada.Real_Time; use Ada.Real_Time;
with Tools; use Tools;
with devicesFSS_V1; use devicesFSS_V1;
with Pkg_PO_Position; use Pkg_PO_Position;
with Pkg_PO_Speed_Altitude; use Pkg_PO_Speed_Altitude;
with Pkg_PO_Status_Record; use Pkg_PO_Status_Record;
with Pkg_PO_Mode; use Pkg_PO_Mode;

package body Pkg_Task_Speed is
   task body Task_Speed is
      Current_Power : Power_Samples_Type;
      Current_Pitch : Pitch_Samples_Type;
      Current_Roll  : Roll_Samples_Type;

      P             : Integer;
      Base_Speed    : Integer;
      Extra_Speed   : Integer;
      Target_Speed  : Integer;
      Final_Speed   : Speed_Samples_Type;
      Current_plane_mode    : Plane_mode;
      
      -- Variables para cálculo de tiempo
      Inicio_CPU : Time;
      Fin_CPU : Time;
      Tiempo_CPU : Ada.Real_Time.Time_Span;

      Siguiente_Instante : Time;
      Intervalo : Time_Span := Milliseconds (300);
   begin
      Siguiente_Instante := Clock + Intervalo;
      loop
         Start_Activity ("Task_Speed launched");
         
         -- Inicio de la tarea
         Inicio_CPU := CLock;
         
	 Current_plane_mode := PO_Mode.Read_Mode_Protected;
         Read_Power (Current_Power);

         Current_Pitch := PO_Position.Read_Pitch_Protected;
         Current_Roll  := PO_Position.Read_Roll_Protected;

         P := Integer (Current_Power);
         if P < 0 then
            P := 0;
         elsif P > 1023 then
            P := 1023;
         end if;

         Base_Speed := (P * 12 + 5) / 10;

         Extra_Speed := 0;
         if Current_Pitch > 0 and Current_Roll /= 0 then
            Extra_Speed := 200;
         elsif Current_Pitch > 0 then
            Extra_Speed := 150;
         elsif Current_Roll /= 0 then
            Extra_Speed := 100;
         end if;

         Target_Speed := Base_Speed + Extra_Speed;

         if Target_Speed <= 300 then
	    Light_2 (On);
	    if (Current_plane_mode = Automatic and Target_speed < 300) then
		Target_speed := 300;
	    end if; 
         elsif Target_Speed >= 1000 then
            Light_2 (On);
	    if (Current_plane_mode = Automatic and Target_speed < 1000) then
		Target_speed := 1000;
	    end if;
	 else 
	    Light_2 (Off);
         end if;

         Final_Speed := Speed_Samples_Type (Target_Speed);
         PO_Speed.Update_Speed_Protected(Final_Speed);

         Set_Speed (Final_Speed);

         -- Guardar Spped, Power, Pitch y Roll en el Record
         PO_Status_Record.Update_Speed_Status(Final_Speed);
         PO_Status_Record.Update_Pilot_Power_Status(Current_Power);
         -- PO_Status_Record.Update_Pitch_Status(Current_Pitch);
         -- PO_Status_Record.Update_Roll_Status(Current_Roll);
         
         -- Fin de la tarea
         Fin_CPU := CLock;
         Tiempo_CPU := Fin_CPU - Inicio_CPU;
         Print_a_String("Speed transcurrido (ms): ");
         Print_an_Integer(Integer(To_Duration(Tiempo_CPU) * 1000));

         Finish_Activity ("Task_Speed Ended");
         delay until Siguiente_Instante;
         Siguiente_Instante := Siguiente_Instante + Intervalo;
      end loop;
   end Task_Speed;
end Pkg_Task_Speed;
