with AUnit.Test_Cases;
package Thwaites_Tests is
   type Thwaites_Case is new AUnit.Test_Cases.Test_Case with null record;
   overriding function Name (T : Thwaites_Case) return AUnit.Message_String;
   overriding procedure Register_Tests (T : in out Thwaites_Case);
end Thwaites_Tests;
