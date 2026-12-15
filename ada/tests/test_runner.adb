with AUnit.Reporter.Text;
with AUnit.Run;
with AUnit.Test_Suites;
with Ada.Command_Line;
with Basic_Tests;

procedure Test_Runner is
   function Suite return AUnit.Test_Suites.Access_Test_Suite is
      S : constant AUnit.Test_Suites.Access_Test_Suite :=
        new AUnit.Test_Suites.Test_Suite;
   begin
      AUnit.Test_Suites.Add_Test (S, new Basic_Tests.Float_Case);
      AUnit.Test_Suites.Add_Test (S, new Basic_Tests.Long_Float_Case);
      AUnit.Test_Suites.Add_Test (S, new Basic_Tests.Error_Case);
      return S;
   end Suite;

   procedure Run is new AUnit.Run.Test_Runner_With_Status (Suite);
   Reporter : AUnit.Reporter.Text.Text_Reporter;
   Status   : AUnit.Status;
   use type AUnit.Status;
begin
   Run (Reporter, Status);
   if Status /= AUnit.Success then
      Ada.Command_Line.Set_Exit_Status (Ada.Command_Line.Failure);
   end if;
end Test_Runner;
