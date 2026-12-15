package body Ricemath_Aero_Basic
  with SPARK_Mode => On
is
   function Invalid (Name : String; Reason : String) return Error is
      N      : constant Natural := Natural'Min (Name'Length, Max_Name);
      R      : constant Natural := Natural'Min (Reason'Length, Max_Reason);
      Result : Error (Invalid_Input);
   begin
      Result.Name_Length := N;
      Result.Name (1 .. N) := Name (Name'First .. Name'First + N - 1);
      Result.Reason_Length := R;
      Result.Reason (1 .. R) := Reason (Reason'First .. Reason'First + R - 1);
      return Result;
   end Invalid;

   function Message (E : Error) return String is
   begin
      case E.Kind is
         when Invalid_Input =>
            return
              "invalid input "
              & E.Name (1 .. E.Name_Length)
              & ": "
              & E.Reason (1 .. E.Reason_Length);

         when Not_Finite    =>
            return "the result is not finite in the type";

         when Not_Converged =>
            declare
               Image : constant String := Natural'Image (E.Steps);
            begin
               return
                 "no convergence after "
                 & Image (Image'First + 1 .. Image'Last)
                 & " steps";
            end;

         when Singular      =>
            return "the linear system is singular";
      end case;
   end Message;
end Ricemath_Aero_Basic;
