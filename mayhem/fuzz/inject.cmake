# Included by CMake right after upstream's top-level `project(Surge ...)` (via
# -DCMAKE_PROJECT_Surge_INCLUDE from mayhem/build.sh). It defers creating the fuzz harness targets
# until the top-level CMakeLists.txt has been fully processed, so `surge-common` exists by then —
# without editing any upstream file. (Deferred code may not add_subdirectory, so the targets are
# created by a function here.)
set(MAYHEM_FUZZ_DIR "${CMAKE_CURRENT_LIST_DIR}")

function(mayhem_add_fuzzers)
  set(targets patch wt wav tuning modpreset formula wtscript query)
  separate_arguments(engine UNIX_COMMAND "$ENV{LIB_FUZZING_ENGINE}")
  set(standalone_main "$ENV{STANDALONE_FUZZ_MAIN}")
  foreach(t ${targets})
    add_executable(fuzz_${t} "${MAYHEM_FUZZ_DIR}/fuzz_${t}.cpp" "${MAYHEM_LSAN_OFF}")
    target_link_libraries(fuzz_${t} PRIVATE surge::surge-common)
    target_link_options(fuzz_${t} PRIVATE ${engine})
    set_target_properties(fuzz_${t} PROPERTIES RUNTIME_OUTPUT_DIRECTORY "${CMAKE_BINARY_DIR}/mayhem-fuzz")

    add_executable(fuzz_${t}-standalone "${MAYHEM_FUZZ_DIR}/fuzz_${t}.cpp"
                   "${MAYHEM_LSAN_OFF}" "${standalone_main}")
    target_link_libraries(fuzz_${t}-standalone PRIVATE surge::surge-common)
    set_target_properties(fuzz_${t}-standalone PROPERTIES RUNTIME_OUTPUT_DIRECTORY "${CMAKE_BINARY_DIR}/mayhem-fuzz")
  endforeach()
endfunction()

cmake_language(DEFER DIRECTORY "${CMAKE_SOURCE_DIR}" CALL mayhem_add_fuzzers)
