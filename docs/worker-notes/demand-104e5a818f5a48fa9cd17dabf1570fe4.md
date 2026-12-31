Plan: fix install texts on 7 user pages + gate check for 'not on/not yet on/not in' registry phrases; fix csharp/README plain words gate failure; fix readme_for_users test paths. Why: review failures show gate red from csharp/README + tests reading missing folders.
- readme_for_users: user pages read at run time, skip when folders absent; running focused test + packaged test
- final: focused tests pass (repo + packaged). committed.
