with AUnit.Test_Cases;
package Thin_Tests is
   type Thin_Case is new AUnit.Test_Cases.Test_Case with null record;
   overriding function Name (T : Thin_Case) return AUnit.Message_String;
   overriding procedure Register_Tests (T : in out Thin_Case);
end Thin_Tests;
