with AUnit.Test_Cases;
package Ops_Tests is
   type Reader_Case is new AUnit.Test_Cases.Test_Case with null record;
   overriding function Name (T : Reader_Case) return AUnit.Message_String;
   overriding procedure Register_Tests (T : in out Reader_Case);
end Ops_Tests;
