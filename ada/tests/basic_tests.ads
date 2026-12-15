with AUnit.Test_Cases;

package Basic_Tests is
   type Float_Case is new AUnit.Test_Cases.Test_Case with null record;
   type Long_Float_Case is new AUnit.Test_Cases.Test_Case with null record;
   type Error_Case is new AUnit.Test_Cases.Test_Case with null record;

   overriding function Name (T : Float_Case) return AUnit.Message_String;
   overriding function Name (T : Long_Float_Case) return AUnit.Message_String;
   overriding function Name (T : Error_Case) return AUnit.Message_String;
   overriding procedure Register_Tests (T : in out Float_Case);
   overriding procedure Register_Tests (T : in out Long_Float_Case);
   overriding procedure Register_Tests (T : in out Error_Case);
end Basic_Tests;
