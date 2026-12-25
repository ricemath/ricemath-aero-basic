with AUnit.Test_Cases;
package Atmosphere_Tests is
   type Atmosphere_Case is new AUnit.Test_Cases.Test_Case with null record;
   overriding function Name (T : Atmosphere_Case) return AUnit.Message_String;
   overriding procedure Register_Tests (T : in out Atmosphere_Case);
end Atmosphere_Tests;
