with AUnit.Test_Cases;
package Panel_Tests is
   type Panel_Case is new AUnit.Test_Cases.Test_Case with null record;
   overriding function Name (T : Panel_Case) return AUnit.Message_String;
   overriding procedure Register_Tests (T : in out Panel_Case);
end Panel_Tests;
