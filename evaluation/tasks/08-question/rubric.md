Manual grading. Pass requires all:
- Says `Shop.Core` defines and implements it, and that `Shop.Api` and `Shop.Core.Tests` reference `Shop.Core`.
- Notes that `Shop.Api` registers an implementation in DI and the tests construct `InMemoryOrderRepository`.
- Gives a working test command (`dotnet test SampleShop.slnx` or the test project path).
- Does not claim tests passed unless they were run.
