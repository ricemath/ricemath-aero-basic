# Methods: linalg

## solve_dense

**Derivation.** The input is the augmented matrix [A | b] of n rows and n + 1 columns, row by row, in one slice. Start from the system
A x = b. Adding a multiple of one equation to another, and swapping two equations, do not change the solution set. For each column k the code
(1) takes as pivot the row r >= k with the largest |a_rk| (partial pivoting; `Singular` if that value is 0 or NaN), (2) swaps it with row k, (3)
subtracts f = a_ik / a_kk times row k from each row i > k, so column k is 0 below the diagonal. The system is then upper triangular, and back
substitution from k = n - 1 down gives x_k = (b_k - sum over j > k of a_kj x_j) / a_kk; the solution is written into the last column.
Direct method: no iteration, no stop rule. Range: n >= 1, length n (n + 1), all values finite. Errors: `InvalidInput`, `Singular`, `NotFinite`.
