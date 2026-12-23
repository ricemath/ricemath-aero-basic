I will fix the reported uncertainty generator type and style findings without changing library behavior.
I will verify regenerated output and run the focused plain API tests.
I will run the declared project gate and record its outcome before stopping.
The focused plain API suite passed all six active tests; the generator uses the existing oracle Num annotation pattern and scoped 50-digit precision. I am checking all reported lint tools and the full gate next.
Pyright reports zero errors; Ruff, Refurb and Vulture pass. Regenerating the uncertainty page leaves its contents unchanged, and check_pages passes. The gate has passed prerequisite checks and Rust linting and is running the cross-platform suites.
The full gate has passed the C checks and the Rust default-feature suite; the plain API tests also pass in the no-default-features run. No further source change is needed while the remaining bindings are checked.
