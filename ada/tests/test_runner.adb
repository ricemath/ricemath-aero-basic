with AUnit.Reporter.Text;
with AUnit.Run;
with AUnit.Test_Suites;
with Ada.Command_Line;
with Basic_Tests;
with Ops_Tests;
with Linalg_Tests;
with Airfoil_Tests;
with Wing_Tests;
with Panel_Tests;
with Thin_Tests;
with Vlm_Tests;
with Doc_Tests;
with Thwaites_Tests;
with Reflex6_Tests;
with Naca6_Thickness_Tests;
with Uncertain_Tests;
with Airspeed_Tests;
with Atmosphere_Tests;

procedure Test_Runner is
   F  : aliased Basic_Tests.Float_Case;
   L  : aliased Basic_Tests.Long_Float_Case;
   E  : aliased Basic_Tests.Error_Case;
   R  : aliased Ops_Tests.Reader_Case;
   G  : aliased Linalg_Tests.Linalg_Case;
   H  : aliased Airfoil_Tests.Airfoil_Case;
   W  : aliased Wing_Tests.Wing_Case;
   P  : aliased Panel_Tests.Panel_Case;
   TH : aliased Thin_Tests.Thin_Case;
   VL : aliased Vlm_Tests.Vlm_Case;
   D  : aliased Doc_Tests.Doc_Case;
   BL : aliased Thwaites_Tests.Thwaites_Case;
   RX : aliased Reflex6_Tests.Reflex6_Case;
   NT : aliased Naca6_Thickness_Tests.Naca6_Thickness_Case;
   UN : aliased Uncertain_Tests.Uncertain_Case;
   AS : aliased Airspeed_Tests.Airspeed_Case;
   AM : aliased Atmosphere_Tests.Atmosphere_Case;
   S  : aliased AUnit.Test_Suites.Test_Suite;

   function Suite return AUnit.Test_Suites.Access_Test_Suite is
   begin
      S.Add_Test (F'Unchecked_Access);
      S.Add_Test (L'Unchecked_Access);
      S.Add_Test (E'Unchecked_Access);
      S.Add_Test (R'Unchecked_Access);
      S.Add_Test (G'Unchecked_Access);
      S.Add_Test (H'Unchecked_Access);
      S.Add_Test (W'Unchecked_Access);
      S.Add_Test (P'Unchecked_Access);
      S.Add_Test (TH'Unchecked_Access);
      S.Add_Test (VL'Unchecked_Access);
      S.Add_Test (D'Unchecked_Access);
      S.Add_Test (BL'Unchecked_Access);
      S.Add_Test (RX'Unchecked_Access);
      S.Add_Test (NT'Unchecked_Access);
      S.Add_Test (UN'Unchecked_Access);
      S.Add_Test (AS'Unchecked_Access);
      S.Add_Test (AM'Unchecked_Access);
      return S'Unchecked_Access;
   end Suite;

   function Run is new AUnit.Run.Test_Runner_With_Status (Suite);
   Reporter : AUnit.Reporter.Text.Text_Reporter;
   use type AUnit.Status;
begin
   if Run (Reporter) /= AUnit.Success then
      Ada.Command_Line.Set_Exit_Status (Ada.Command_Line.Failure);
   end if;
end Test_Runner;
