with AUnit.Assertions; use AUnit.Assertions;
with Ada.Text_IO;
with Ricemath_Aero_Basic; use Ricemath_Aero_Basic;
with Ricemath_Aero_Basic.Constants;

package body Basic_Tests is
   --  The Rust values: A4 is -0.1015 or -0.1036, D4 is four times A4 (src/naca4.rs).
   generic
      type Real is digits <>;
   procedure Check_Constants;

   procedure Check_Constants is
      package C is new Ricemath_Aero_Basic.Constants (Real);
   begin
      Assert (C.A4 (Open) = Real (-0.1015_0), "a4 open");
      Assert (C.A4 (Closed) = Real (-0.1036_0), "a4 closed");
      Assert (C.D4 (Open) = Real (-0.406), "d4 open");
      Assert (C.D4 (Closed) = Real (-0.4144), "d4 closed");
   end Check_Constants;

   procedure Constants_Float (T : in out AUnit.Test_Cases.Test_Case'Class) is
      procedure Run is new Check_Constants (Float);
      pragma Unreferenced (T);
   begin
      Run;
   end Constants_Float;

   procedure Constants_Long (T : in out AUnit.Test_Cases.Test_Case'Class) is
      procedure Run is new Check_Constants (Long_Float);
      pragma Unreferenced (T);
   begin
      Run;
   end Constants_Long;

   --  The Version of Cargo.toml.
   procedure Version_Test (T : in out AUnit.Test_Cases.Test_Case'Class) is
      pragma Unreferenced (T);
      File : Ada.Text_IO.File_Type;
      Found : Boolean := False;
   begin
      Ada.Text_IO.Open (File, Ada.Text_IO.In_File, "Cargo.toml");
      while not Found and then not Ada.Text_IO.End_Of_File (File) loop
         declare
            Line : constant String := Ada.Text_IO.Get_Line (File);
         begin
            if Line'Length > 11 and then Line (1 .. 11) = "version = """ then
               Found := True;
               Assert (Line (12 .. Line'Last - 1) = Version, "version");
            end if;
         end;
      end loop;
      Ada.Text_IO.Close (File);
      Assert (Found, "Cargo.toml has a version");
   end Version_Test;

   --  The Display texts of src/error.rs.
   procedure Text_Test (T : in out AUnit.Test_Cases.Test_Case'Class) is
      pragma Unreferenced (T);
   begin
      Assert (Message (Invalid ("t", "must be finite"))
              = "invalid input t: must be finite", "invalid input");
      Assert (Message (Error'(Kind => Not_Finite))
              = "the result is not finite in the type", "not finite");
      Assert (Message (Error'(Kind => Not_Converged, Steps => 50))
              = "no convergence after 50 steps", "not converged");
      Assert (Message (Error'(Kind => Singular))
              = "the linear system is singular", "singular");
      Assert (Message (Error'(Kind => Not_Converged, Steps => 0))
              = "no convergence after 0 steps", "zero steps");
   end Text_Test;

   overriding function Name (T : Float_Case) return AUnit.Message_String is
      pragma Unreferenced (T);
   begin
      return AUnit.Format ("Float");
   end Name;

   overriding function Name (T : Long_Float_Case) return AUnit.Message_String is
      pragma Unreferenced (T);
   begin
      return AUnit.Format ("Long_Float");
   end Name;

   overriding function Name (T : Error_Case) return AUnit.Message_String is
      pragma Unreferenced (T);
   begin
      return AUnit.Format ("Error");
   end Name;

   overriding procedure Register_Tests (T : in out Float_Case) is
   begin
      AUnit.Test_Cases.Registration.Register_Routine
        (T, Constants_Float'Access, "constants equal the Rust values");
   end Register_Tests;

   overriding procedure Register_Tests (T : in out Long_Float_Case) is
   begin
      AUnit.Test_Cases.Registration.Register_Routine
        (T, Constants_Long'Access, "constants equal the Rust values");
   end Register_Tests;

   overriding procedure Register_Tests (T : in out Error_Case) is
   begin
      AUnit.Test_Cases.Registration.Register_Routine
        (T, Version_Test'Access, "Version equals Cargo.toml");
      AUnit.Test_Cases.Registration.Register_Routine
        (T, Text_Test'Access, "error texts equal the Rust text");
   end Register_Tests;
end Basic_Tests;
