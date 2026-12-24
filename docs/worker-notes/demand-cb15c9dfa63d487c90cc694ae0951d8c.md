Start: inspect matlab MEX gateway and how uncertainty was done for other bindings (java, go); then port to matlab. Check what already exists first.
Plan: gen_mex.py emits rm_mex_measured[] adapters over *_propagate (C ABI exists); mex_core.c measured path only on nonnumeric arg; .m display_text kinds; docs/matlab.md section; octave tests + bdd feature. 00:45:48
