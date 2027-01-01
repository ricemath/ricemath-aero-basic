# Excel XLL

The XLL calls the C library from 64-bit Excel for Windows.
See [the XLL page](../docs/excel-xll.md) for installation and the function list.

`=AEROBASIC.VERSION()` returns the linked C library version as text and takes no arguments.
The console harness checks registration and compares the result with `rm_aerobasic_version()`.
