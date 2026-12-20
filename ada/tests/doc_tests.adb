with AUnit.Assertions; use AUnit.Assertions;
with Ada.Characters.Handling;
with Ada.Characters.Latin_1;
with Ada.Directories;
with Ada.Strings.Fixed;
with Ada.Strings.Unbounded;
with Ada.Text_IO;
with Example;

package body Doc_Tests is
   Lf : constant Character := Ada.Characters.Latin_1.LF;

   --  The text of a file, each line ended by Lf.
   function Read_File (Path : String) return String is
      use Ada.Strings.Unbounded;
      File : Ada.Text_IO.File_Type;
      Text : Unbounded_String;
   begin
      Ada.Text_IO.Open (File, Ada.Text_IO.In_File, Path);
      while not Ada.Text_IO.End_Of_File (File) loop
         Append (Text, Ada.Text_IO.Get_Line (File) & Lf);
      end loop;
      Ada.Text_IO.Close (File);
      return To_String (Text);
   end Read_File;

   --  The line that starts at Pos, without its Lf. Pos moves to the next line.
   function Next_Line (S : String; Pos : in out Integer) return String is
      Stop : constant Natural := Ada.Strings.Fixed.Index (S, "" & Lf, Pos);
      Last : constant Integer := (if Stop = 0 then S'Last else Stop - 1);
      Line : constant String := (if Pos > S'Last then "" else S (Pos .. Last));
      Flat : constant String (1 .. Line'Length) := Line;
   begin
      Pos := Last + 2;
      return Flat;
   end Next_Line;

   --  Fails with the number and the text of the first line that differs.
   procedure Compare (What, Want, Got : String) is
      W : Integer := Want'First;
      G : Integer := Got'First;
      N : Positive := 1;
   begin
      while W <= Want'Last or else G <= Got'Last loop
         declare
            Expect : constant String := Next_Line (Want, W);
            Actual : constant String := Next_Line (Got, G);
         begin
            Assert
              (Expect = Actual,
               What & " line" & N'Image & " differs: the page has """
               & Expect & """ but the program has """ & Actual & """");
         end;
         N := N + 1;
      end loop;
   end Compare;

   --  Each public subprogram has a section in its language or expansion page.
   procedure Functions_Documented (T : in out AUnit.Test_Cases.Test_Case'Class) is
      pragma Unreferenced (T);
      use Ada.Directories;
      Main_Page : constant String :=
        Ada.Characters.Handling.To_Lower (Read_File ("docs/ada.md"));
      Search : Search_Type;
      Item   : Directory_Entry_Type;
   begin
      Start_Search (Search, "ada/src", "*.ads");
      while More_Entries (Search) loop
         Get_Next_Entry (Search, Item);
         declare
            Base : constant String := Base_Name (Simple_Name (Item));
            Expansion : constant Boolean := Base = "ricemath_aero_basic-thwaites";
            Page : constant String :=
              (if Expansion then Ada.Characters.Handling.To_Lower
                 (Read_File ("docs/expansion/x38-boundary-layers-thwaites-int.md"))
               else Main_Page);
            Prefix : constant String := (if Expansion then "ada_" else "");
            Dash : constant Natural := Ada.Strings.Fixed.Index (Base, "-", Going => Ada.Strings.Backward);
            Pkg  : constant String :=
              (if Dash = 0 then "" else Base (Dash + 1 .. Base'Last) & "_");
            Spec : constant String := Read_File (Full_Name (Item));
            Pos  : Integer := Spec'First;
         begin
            while Base /= "ricemath_aero_basic-float_ops" and then Pos <= Spec'Last loop
               declare
                  Line  : constant String := Next_Line (Spec, Pos);
                  Kind  : constant Natural :=
                    (if Line'Length > 14 and then Line (1 .. 13) = "   procedure " then 13
                     elsif Line'Length > 12 and then Line (1 .. 12) = "   function " then 12
                     else 0);
                  Stop  : constant Natural :=
                    (if Kind = 0 then 0 else Ada.Strings.Fixed.Index (Line (Kind + 1 .. Line'Last), " "));
                  Name  : constant String :=
                    (if Kind = 0 then ""
                     else Ada.Characters.Handling.To_Lower
                       (Line (Kind + 1 .. (if Stop = 0 then Line'Last else Stop - 1))));
               begin
                  if Name /= "" and then (Name'Length < 3 or else Name (1 .. 3) /= "gap") then
                     Assert
                       (Ada.Strings.Fixed.Index (Page, "### " & Prefix & Name & Lf) > 0
                        or else Ada.Strings.Fixed.Index (Page, "### " & Prefix & Pkg & Name & Lf) > 0,
                        "Ada documentation has no section for " & Base & " " & Name);
                  end if;
               end;
            end loop;
         end;
      end loop;
      End_Search (Search);
   end Functions_Documented;

   --  The first ada block and the text block after it are the example.
   procedure Example_Equals_Page (T : in out AUnit.Test_Cases.Test_Case'Class) is
      pragma Unreferenced (T);
      Page  : constant String := Read_File ("docs/ada.md");
      Open  : constant Natural := Ada.Strings.Fixed.Index (Page, "```ada" & Lf);
      Close : constant Natural := Ada.Strings.Fixed.Index (Page, "```" & Lf, Open + 7);
      Text  : constant Natural := Ada.Strings.Fixed.Index (Page, "```text" & Lf, Close);
      Stop  : constant Natural := Ada.Strings.Fixed.Index (Page, "```" & Lf, Text + 8);
   begin
      Assert (Open > 0 and then Close > 0 and then Text > 0 and then Stop > 0, "example blocks");
      Compare ("example code of docs/ada.md", Page (Open + 7 .. Close - 1),
               Read_File ("ada/examples/example.adb"));
      Compare ("example output of docs/ada.md", Page (Text + 8 .. Stop - 1),
               Example.Output & Lf);
   end Example_Equals_Page;

   overriding function Name (T : Doc_Case) return AUnit.Message_String is
      pragma Unreferenced (T);
   begin
      return AUnit.Format ("Doc");
   end Name;

   overriding procedure Register_Tests (T : in out Doc_Case) is
   begin
      AUnit.Test_Cases.Registration.Register_Routine
        (T, Functions_Documented'Access, "every public function is documented");
      AUnit.Test_Cases.Registration.Register_Routine
        (T, Example_Equals_Page'Access, "the example equals docs/ada.md");
   end Register_Tests;
end Doc_Tests;
