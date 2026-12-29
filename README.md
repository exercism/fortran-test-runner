[![Gitpod Ready-to-Code](https://img.shields.io/badge/Gitpod-ready--to--code-blue?logo=gitpod)](https://gitpod.io/#https://github.com/pclausen/fortran-test-runner)

# Exercism Fortran Test Runner

Docker image used for automatic testing of the Fortran track's exercises.

This test runner, much like the ones for other tracks, **must** respect the [specified interface][test-runner-interface].

Since the test runners are deployed as Docker images the [related specification][test-runner-docker] **must** be respected for the Dockerfile.

# Running tests

To run tests:

1. Open project's root in terminal
2. Run `./test.sh`

This will compile and run tests for all exercises in the `tests` folder, it will fail if the output file `result.json` is different from the expected one for the exercise.

If you want to run specific tests:

1. Open project's root in terminal
2. Run `./test.sh <EXERCISE_SLUG_1> <EXERCISE_SLUG_2>`

In both cases you can show more informations, like Docker output, by using the flag `-v` or `--verbose`.

# Features

Every `results.json` has a `features` key, which lists the features supported by this test runner.
It takes the place of the `version` key.

```json
"features": {
  "tests": ["results_per_test", "task_ids"]
}
```

| Feature | Meaning |
|---|---|
| `tests.results_per_test` | `results.json` has a result for each test. |
| `tests.task_ids` | Each test in `results.json` can have a `task_id`. |

# How it works

On the Fortran track students use CMake to build the exercises.
The test runner calls gfortran directly, with the same options as the track's `CMakeLists.txt`, and links each solution with the testlib compiled at image build.

The tests of a concept exercise call `set_task` from the testlib, which gives each result a `task_id` and makes `results.json` version 3.
For those results, `bin/test-code.awk` finds each test's `assert_equal` statement in the test file by its description, and the runner puts it in the test's `test_code`, since students cannot see the tests of a concept exercise.

[test-runner-interface]: https://exercism.org/docs/building/tooling/test-runners/interface
[test-runner-docker]: https://exercism.org/docs/building/tooling/test-runners/docker
[cmake]: https://cmake.org/
[catch-lib]: https://github.com/catchorg/Catch2
[junit]: https://junit.org/junit5/
[junitparser-lib]: https://github.com/gastlygem/junitparser
