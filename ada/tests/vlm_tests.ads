with AUnit.Test_Cases;
package Vlm_Tests is
   type Vlm_Case is new AUnit.Test_Cases.Test_Case with null record;
   overriding function Name (T : Vlm_Case) return AUnit.Message_String;
   overriding procedure Register_Tests (T : in out Vlm_Case);
end Vlm_Tests;
