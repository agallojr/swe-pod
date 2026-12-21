# Doc: the tests

Test code is code: the code's definition and its standards apply. This
says only where each kind lives and how it is named.

- **Unit tests:** in the code repo with the code they test, written by the
  builder.
- **Blind tests:** project-level, written by the test agent from the spec,
  the design's Interface and the test plan, never from the code. They live
  in the Project Space, never a code repo:
  - during a change, `changes/<id>/tests/`;
  - after integrate, the kept ones in `tests/<id>/`, the regression suite.
- **Names:** `test_R<n>_S<m>_<slug>` for a scenario's test,
  `test_T<n>_TS<k>_<slug>` for a builder's suggestion the lead routed to
  the test agent. Fixtures go in a `fixtures/` folder beside the tests.
- A test's class, expected time, caps and the files it reads are its test
  plan row, not lines in the test.
