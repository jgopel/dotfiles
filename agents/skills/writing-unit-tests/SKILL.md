---
name: writing-unit-tests
description: Conventions for how to write unit tests. Use when adding, modifying, or reviewing unit tests.
---

# Writing tests

The purpose of a suite of tests is to tell a story about how an interface is
intended to be used, and what it contemplates (and sometimes what it does not
contemplate). A user looking for documentation on an interface should be able to
quickly read the tests and come away with a good understanding of what the
interface is intended to do. This is beneficial over prose as it's able to
guarantee that what is written is the truth, since running the tests proves they
pass.

## Black box testing

When writing tests, test the features the interface provides, not the interface
itself or the details of how it's held. If we have an object we're trying to
test called `Cup`, prefer writing a test called "a new cup is empty" to a test
called "is_empty() correctly reports empty cup". Long test names are fine.
Follow Kevlin Henney's guidance on testing.

Avoid writing tests that look at private things like `cup.state` to observe
fullness.

If an interface is not exposed that is useful (or necessary!) for testing, stop
and inform the user and ask how to proceed.

White box is fine for setup, but for action and assertion, prefer black box
testing.

## Errata

- Tests should be able to be verified to be correct by inspection, this
  sometimes means test code might be a bit more verbose. Helpers are OK to
  address verbosity, but only where they do not interfere with clarity. When
  considering introducing helpers, prefer using FRU from a default value
  instead.
- Use the arrange, act, assert pattern. No need to label sections, just make
  sure to follow that logical grouping.
- Use parameterization sparingly, and never parameterize directly on
  expectations. EG: Success and failure cases should be different tests, not a
  single test parameterized on its expectation.
- Difficult to test interfaces are a code smell. If an interface is difficult to
  test, stop and ask for guidance.
- Generally we subscribe to the London-school of testing. Avoid testing
  additional layers of code where reasonable. Avoid testing third party code
  where reasonable. Avoid mocks in favor of fakes.
- Prefer (to use Rust parlance) checks to asserts. Only assert when it's
  necessary for the correctness of a later check. EG: Assert that a vector has 5
  elements before checking the properties of the 5th element.
- Prefer a single check on the whole dataset to a check per element in the
  dataset.
- When making comparisons, consider the output of the failed comparison. It's
  more helpful to know what was in a list that was expected to be empty than to
  just know it wasn't empty.
