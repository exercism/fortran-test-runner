! A concept exercise's tests: they call set_task, so the results are version 3,
! and the test runner fills in each test's test_code from this file.
program example_concept_tasks_test_main
  use TesterMain
  use example_concept_tasks
  implicit none

  ! Task 1: a description with a doubled quote and a ! that is not a comment
  call set_task(1)
  call assert_equal(40, expected_bake_time, "the ""expected"" bake time! in minutes")

  ! Task 2: continuation lines, a trailing comment and an apostrophe-quoted description
  call set_task(2)
  call assert_equal(2, preparation_time(1), &
                    "one layer")  ! a comment after the statement
  call assert_equal(8, &
    & preparation_time(4), 'four layers')

  ! Task 3: failing tests, and two tests with the same description,
  ! which keep the test_code that TesterMain wrote
  call set_task(3)
  call assert_equal(30, remaining_time(10), "after 10 minutes")
  call assert_equal(40, remaining_time(0), "at the start")
  call assert_equal(40, remaining_time(0), "at the start")

  call test_report()

end program example_concept_tasks_test_main
