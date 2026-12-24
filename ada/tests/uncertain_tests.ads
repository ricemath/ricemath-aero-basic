with AUnit.Test_Cases;
package Uncertain_Tests is
   type Uncertain_Case is new AUnit.Test_Cases.Test_Case with null record;
   overriding function Name (T : Uncertain_Case) return AUnit.Message_String;
   overriding procedure Register_Tests (T : in out Uncertain_Case);
end Uncertain_Tests;
