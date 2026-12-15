package body Fixture_Replay is
   use Fixture_Reader;
   use Ricemath_Aero_Basic;

   Want_Columns : constant String :=
     "function,method,case,args,index,error,o,scale,k,x";

   function File_Name (Is_32 : Boolean) return String
   is (if Is_32 then "cases_f32.tsv" else "cases.tsv");

   function Read_Cases (Is_32 : Boolean) return Case_Vectors.Vector is
      Path   : constant String := "tests/fixtures/" & File_Name (Is_32);
      T      : constant Table := Read (Path);
      Joined : Unbounded_String;
      Result : Case_Vectors.Vector;
   begin
      for Name of T.Columns loop
         Append (Joined, (if Joined = "" then "" else ",") & To_String (Name));
      end loop;
      if To_String (Joined) /= Want_Columns then
         raise Fixture_Error with Path & ": bad columns";
      end if;
      for I in T.Rows.First_Index .. T.Rows.Last_Index loop
         declare
            F : constant Field_Vectors.Vector := T.Rows (I);
            C : Row;
            P : Boolean;
         begin
            C.Line := T.Lines (I);
            C.Func := F (0);
            C.Method := F (1);
            C.Label := F (2);
            C.Args := Floats (To_String (F (3)));
            C.Index := Natural'Value (To_String (F (4)));
            C.Error := F (5);
            Parse_Float (To_String (F (6)), C.O, P);
            Parse_Float (To_String (F (7)), C.Scale, P);
            Parse_Float (To_String (F (8)), C.K, P);
            Parse_Float (To_String (F (9)), C.X, C.Has_X);
            Result.Append (C);
         exception
            when Constraint_Error | Fixture_Error =>
               raise Fixture_Error
                 with Path & " line" & Natural'Image (T.Lines (I)) & ": bad row";
         end;
      end loop;
      return Result;
   end Read_Cases;

   function Error_Text (E : Error) return String is
   begin
      case E.Kind is
         when Invalid_Input =>
            return "InvalidInput:" & E.Name (1 .. E.Name_Length);
         when Not_Finite =>
            return "NotFinite";
         when Not_Converged =>
            return "NotConverged";
         when Singular =>
            return "Singular";
      end case;
   end Error_Text;

   function Check (C : Row; R : Result; Eps : Long_Float) return String is
      At_Row : constant String :=
        To_String (C.Func) & " " & To_String (C.Method) & " "
        & To_String (C.Label) & " line" & C.Line'Image;
      Bound  : constant Long_Float := C.K * Eps * C.Scale;
   begin
      if C.Error /= "-" then
         return (if R.Error_Text = C.Error then ""
                 else At_Row & ": expected " & To_String (C.Error)
                      & ", got " & To_String (R.Error_Text));
      elsif R.Error_Text /= "" then
         return At_Row & ": error " & To_String (R.Error_Text);
      elsif not (abs (R.Value - C.O) <= Bound) then
         return At_Row & ": route O: got " & R.Value'Image;
      elsif C.Has_X and then not (abs (R.Value - C.X) <= Bound + abs (C.X - C.O))
      then
         return At_Row & ": route X: got " & R.Value'Image;
      end if;
      return "";
   end Check;

   function Replay
     (Cases : Case_Vectors.Vector; Func : String; Is_32 : Boolean;
      Eval  : Evaluator) return Report
   is
      Eps : constant Long_Float := (if Is_32 then 2.0 ** (-23) else 2.0 ** (-52));
      Out_Report : Report;
   begin
      for C of Cases loop
         if C.Func = Func then
            declare
               R    : constant Result := Eval (C);
               Text : constant String := Check (C, R, Eps);
            begin
               Out_Report.Rows := Out_Report.Rows + 1;
               if C.Error /= "-" then
                  Out_Report.Error_Rows := Out_Report.Error_Rows + 1;
               else
                  if C.Has_X then
                     Out_Report.X_Rows := Out_Report.X_Rows + 1;
                  end if;
                  Out_Report.Worst :=
                    Long_Float'Max
                      (Out_Report.Worst,
                       abs (R.Value - C.O) / (Eps * C.Scale));
               end if;
               if Text /= "" then
                  Out_Report.Failures := Out_Report.Failures + 1;
                  Append (Out_Report.Text, Text & ASCII.LF);
               end if;
            end;
         end if;
      end loop;
      return Out_Report;
   end Replay;
end Fixture_Replay;
