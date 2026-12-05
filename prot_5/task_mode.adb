with Ada.Real_Time; use Ada.Real_Time;
with Tools; use Tools;
with Interrupt_Handler; use Interrupt_Handler;
with Pkg_PO_Mode; use Pkg_PO_Mode;

package body task_Mode is

    task body Task_Mode is
    	-- Variables para cálculo de tiempo
      	Inicio_CPU : Time;
      	Fin_CPU : Time;
      	Tiempo_CPU : Ada.Real_Time.Time_Span;
    begin
    	loop
            -- Se duerme aqui hasta que el piloto pulse el boton
            Handler_PO.Wait_Press;

            Start_Activity ("Task_Mode launched");
            
            -- Inicio de la tarea
            Inicio_CPU := Clock;

            -- Alterna entre automatico y manual
            PO_Mode.Change_Mode_Protected;
            
            -- Fin de la tarea
            Fin_CPU := Clock;
            Tiempo_CPU := Fin_CPU - Inicio_CPU;
            Print_a_String("Mode transcurrido (ms): ");
            Print_an_Integer(Integer(To_Duration(Tiempo_CPU) * 1000));

            Finish_Activity ("Task_Mode Ended");
        end loop;
    end Task_Mode;

end task_mode;

