with Ada.Real_Time; use Ada.Real_Time;
with Tools; use Tools;
with devicesFSS_V1; use devicesFSS_V1;
with Pkg_PO_Position; use Pkg_PO_Position;
with Pkg_PO_Evading_State; use Pkg_PO_Evading_State;
with Pkg_PO_Status_Record; use Pkg_PO_Status_Record;
with Pkg_PO_Speed_Altitude; use Pkg_PO_Speed_Altitude;
with Pkg_PO_Mode; use Pkg_PO_Mode;

package body Pkg_Task_Position_Altitude is
   task body Task_Position_Altitude is
      Current_J      : Joystick_Samples_Type := (0, 0);
      Target_Pitch   : Pitch_Samples_Type := 0;
      Target_Roll    : Roll_Samples_Type := 0;
      Aircraft_Pitch : Pitch_Samples_Type;
      Aircraft_Roll  : Roll_Samples_Type;

      Current_A          : Altitude_Samples_Type := 8000;
      Current_Plane_Mode : Plane_Mode;

      Siguiente_Instante : Time;
      Intervalo          : Time_Span := Milliseconds (200);
   begin
      Siguiente_Instante := Big_Bang + Intervalo;
      loop
         Start_Activity ("Task_Position_Altitude launched");

         -- Leer modo manual/automatico
         Current_Plane_Mode := PO_Mode.Read_Mode_Protected;

         -- Lee Joystick del piloto
         Read_Joystick (Current_J);

         -- Lee altitud y la guarda
         Current_A := Read_Altitude;
         PO_Altitude.Update_Altitude_Protected (Current_A);
         PO_Status_Record.Update_Altitude_Status (Current_A);

         -- Aviso de altitud con Luz 1
         if Current_A < 2500 or Current_A > 9500 then
            Light_1 (On);
         else
            Light_1 (Off);
         end if;

         -- Solo se cede el control durante una evasion en modo automatico.
         if not (Current_Plane_Mode = Automatic
                 and then PO_Evading_State.Read_Evading_State)
         then
            -- Pitch y roll pedidos por el joystick
            Target_Pitch := Pitch_Samples_Type (Current_J (x));
            Target_Roll  := Roll_Samples_Type (Current_J (y));

            -- Zona muerta de [-3, +3] grados
            if Target_Pitch <= 3 and Target_Pitch >= -3 then
               Target_Pitch := 0;
            end if;

            if Target_Roll <= 3 and Target_Roll >= -3 then
               Target_Roll := 0;
            end if;

            -- Limites fisicos de la aeronave (se entiende que son limitaciones de la aeronave y no depende del modo automático/manual): +-30 cabeceo, +-45 alabeo
            if Target_Pitch > 30 then
               Target_Pitch := 30;
            elsif Target_Pitch < -30 then
               Target_Pitch := -30;
            end if;

            if Target_Roll > 45 then
               Target_Roll := 45;
            elsif Target_Roll < -45 then
               Target_Roll := -45;
            end if;

            -- Nivelacion por altitud (solo automatico)
            -- si intenta seguir descendiendo (<= 2000) o ascendiendo (>= 10000)
            if Current_Plane_Mode = Automatic then
               if Target_Pitch > 0 and Current_A >= 10000 then
                  Target_Pitch := 0;
               elsif Target_Pitch < 0 and Current_A <= 2000 then
                  Target_Pitch := 0;
               end if;
            end if;

            -- Avisos de alabeo, cada uno con su bandera
            PO_Status_Record.Update_Warning_Roll_High (Target_Roll > 35);
            PO_Status_Record.Update_Warning_Roll_Low (Target_Roll < -35);

            -- Actualizar posicion y escribir en la aeronave
            PO_Position.Update_Roll_Protected (Target_Roll);
            PO_Position.Update_Pitch_Protected (Target_Pitch);

            Set_Aircraft_Pitch (Target_Pitch);
            Set_Aircraft_Roll (Target_Roll);
         end if;

         Aircraft_Pitch := Read_Pitch;
         Aircraft_Roll  := Read_Roll;

         -- Actualizar los valores de Joystick, Pitch y Roll
         PO_Status_Record.Update_Pitch_Status (Aircraft_Pitch);
         PO_Status_Record.Update_Roll_Status (Aircraft_Roll);
         PO_Status_Record.Update_Joystick_Status (Current_J);

         Finish_Activity ("Task_Position_Altitude Ended");
         delay until Siguiente_Instante;
         Siguiente_Instante := Siguiente_Instante + Intervalo;
      end loop;
   end Task_Position_Altitude;
end Pkg_Task_Position_Altitude;
