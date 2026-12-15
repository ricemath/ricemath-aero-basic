with AUnit.Test_Cases;
package Wing_Tests is
   type Wing_Case is new AUnit.Test_Cases.Test_Case with null record;
   overriding function Name (T : Wing_Case) return AUnit.Message_String;
   overriding procedure Register_Tests (T : in out Wing_Case);
end Wing_Tests;
