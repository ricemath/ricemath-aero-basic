with AUnit.Test_Cases;
package Airfoil_Tests is
   type Airfoil_Case is new AUnit.Test_Cases.Test_Case with null record;
   overriding function Name (T : Airfoil_Case) return AUnit.Message_String;
   overriding procedure Register_Tests (T : in out Airfoil_Case);
end Airfoil_Tests;
