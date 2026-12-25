with AUnit.Test_Cases;

package Airspeed_Tests is
   type Airspeed_Case is new AUnit.Test_Cases.Test_Case with null record;

   overriding
   function Name (T : Airspeed_Case) return AUnit.Message_String;

   overriding
   procedure Register_Tests (T : in out Airspeed_Case);
end Airspeed_Tests;
