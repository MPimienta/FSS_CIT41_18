with Ada.Text_IO;
package body Kernel.Serial_Output is
   procedure Put (S : String) is begin Ada.Text_IO.Put (S); end Put;
   procedure Put_Line (S : String) is begin Ada.Text_IO.Put_Line (S); end Put_Line;
   procedure Put (C : Character) is begin Ada.Text_IO.Put (C); end Put;
   procedure New_Line is begin Ada.Text_IO.New_Line; end New_Line;
end Kernel.Serial_Output;
