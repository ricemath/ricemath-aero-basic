*> Buffers of the test program: results, work space and tables of numbers.
*> The detail struct is in rm-aerobasic.cpy. Doubles are COMP-2.
01 RM-OUT-TABLE.
   05 RM-OUT COMP-2 OCCURS 8 TIMES.
01 RM-WORK-TABLE.
   05 RM-WORK COMP-2 OCCURS 20000 TIMES.
01 RM-NUM-TABLE.
   05 RM-NUM COMP-2 OCCURS 32 TIMES.
01 RM-SLOPE-TABLE.
   05 RM-SLOPE COMP-2 OCCURS 256 TIMES.
01 RM-REF-TABLE.
   05 RM-REF COMP-2 OCCURS 2 TIMES.
