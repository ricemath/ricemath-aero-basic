with Ada.Text_IO;
with Example;

--  Prints the output of the example of docs/ada.md.
procedure Example_Main is
begin
   Ada.Text_IO.Put_Line (Example.Output);
end Example_Main;
