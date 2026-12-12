module example_concept_tasks
  implicit none

  integer, parameter :: expected_bake_time = 40

contains

  integer function preparation_time(layers)
    integer, intent(in) :: layers
    preparation_time = 2 * layers
  end function

  ! Fails: should be expected_bake_time - elapsed
  integer function remaining_time(elapsed)
    integer, intent(in) :: elapsed
    remaining_time = elapsed
  end function

end module
