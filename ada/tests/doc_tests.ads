with AUnit.Test_Cases;

package Doc_Tests is
   type Doc_Case is new AUnit.Test_Cases.Test_Case with null record;

   overriding function Name (T : Doc_Case) return AUnit.Message_String;
   overriding procedure Register_Tests (T : in out Doc_Case);
end Doc_Tests;
