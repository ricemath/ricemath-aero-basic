with AUnit.Test_Cases;
package Linalg_Tests is
   type Linalg_Case is new AUnit.Test_Cases.Test_Case with null record;
   overriding function Name (T : Linalg_Case) return AUnit.Message_String;
   overriding procedure Register_Tests (T : in out Linalg_Case);
end Linalg_Tests;
