with Ada.Containers.Vectors;
with Ada.Strings.Unbounded; use Ada.Strings.Unbounded;
with Fixture_Reader;
with Ricemath_Aero_Basic;

--  The replay helper, with the rules of tests/common/mod.rs.
--  Route O: |y - o| <= k * eps * scale. Route X, where the row has an x:
--  |y - x| <= k * eps * scale + |x - o|. An error row needs the named error.
package Fixture_Replay is
   type Case is record
      Func, Method, Label, Error : Unbounded_String;
      Args                       : Fixture_Reader.Float_Vectors.Vector;
      Index                      : Natural := 0;
      O, Scale, K, X             : Long_Float := 0.0;
      Has_X                      : Boolean := False;
      Line                       : Natural := 0;
   end record;

   package Case_Vectors is new Ada.Containers.Vectors (Natural, Case);

   --  The file name: cases.tsv, or cases_f32.tsv when Is_32.
   function File_Name (Is_32 : Boolean) return String;

   --  The cases of the file in tests/fixtures/. Raises Fixture_Error with
   --  the line of a bad row.
   function Read_Cases (Is_32 : Boolean) return Case_Vectors.Vector;

   --  The fixture text of an error: NotFinite, InvalidInput:<name> and so on.
   function Error_Text (E : Ricemath_Aero_Basic.Error) return String;

   --  What a function gave for one case. Error_Text is empty for a value.
   type Result is record
      Error_Text : Unbounded_String;
      Value      : Long_Float := 0.0;
   end record;

   type Evaluator is access function (C : Case) return Result;

   type Report is record
      Rows, Error_Rows, X_Rows : Natural := 0;
      Worst                    : Long_Float := 0.0;
      Failures                 : Natural := 0;
      Text                     : Unbounded_String;
   end record;

   --  Checks one case against its result. Returns "" or the failure text.
   function Check (C : Case; R : Result; Eps : Long_Float) return String;

   --  Replays every row of one function through Eval.
   function Replay
     (Cases : Case_Vectors.Vector; Func : String; Is_32 : Boolean;
      Eval  : Evaluator) return Report;
end Fixture_Replay;
