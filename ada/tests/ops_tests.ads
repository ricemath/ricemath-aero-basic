with AUnit.Test_Cases;

--  Tests of the fixture reader, the replay helper and the float helpers.
package Ops_Tests is
   type Reader_Case is new AUnit.Test_Cases.Test_Case with null record;
   type Helper_Case is new AUnit.Test_Cases.Test_Case with null record;

   overriding function Name (T : Reader_Case) return AUnit.Message_String;
   overriding function Name (T : Helper_Case) return AUnit.Message_String;
   overriding procedure Register_Tests (T : in out Reader_Case);
   overriding procedure Register_Tests (T : in out Helper_Case);
end Ops_Tests;
