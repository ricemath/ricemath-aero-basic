with AUnit.Test_Cases;
package Naca6_Thickness_Tests is
   type Naca6_Thickness_Case is new AUnit.Test_Cases.Test_Case
   with null record;
   overriding
   function Name (T : Naca6_Thickness_Case) return AUnit.Message_String;
   overriding
   procedure Register_Tests (T : in out Naca6_Thickness_Case);
end Naca6_Thickness_Tests;
