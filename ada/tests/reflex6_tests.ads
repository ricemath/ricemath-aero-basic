with AUnit.Test_Cases;
package Reflex6_Tests is
   type Reflex6_Case is new AUnit.Test_Cases.Test_Case with null record;
   overriding function Name (T : Reflex6_Case) return AUnit.Message_String;
   overriding procedure Register_Tests (T : in out Reflex6_Case);
end Reflex6_Tests;
