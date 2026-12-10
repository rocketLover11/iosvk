if(NOT LIB_VERSION OR NOT INFO_VERSION)
    message(FATAL_ERROR "LIB_VERSION/INFO_VERSION empty (LIB_VERSION='${LIB_VERSION}', INFO_VERSION='${INFO_VERSION}')")
endif()

function(iosvk_make_deb component version deb name)
    execute_process(
        COMMAND "${CPACK_COMMAND}" -G DEB --config "${BUILD_DIR}/CPackConfig.cmake"
                -D CPACK_COMPONENTS_ALL=${component}
                -D CPACK_PACKAGE_VERSION=${version}
        WORKING_DIRECTORY "${BUILD_DIR}"
        RESULT_VARIABLE rc)
    if(NOT rc EQUAL 0)
        message(FATAL_ERROR "cpack failed for ${component}")
    endif()

    find_program(AR_EXE NAMES ar llvm-ar REQUIRED)
    find_program(TAR_EXE NAMES tar REQUIRED)

    set(deb "${BUILD_DIR}/${deb}")
    set(work "${BUILD_DIR}/_repack_${component}")
    file(REMOVE_RECURSE "${work}")
    file(MAKE_DIRECTORY "${work}/ctl")

    execute_process(COMMAND "${AR_EXE}" x "${deb}" WORKING_DIRECTORY "${work}" RESULT_VARIABLE rc ERROR_VARIABLE err)
    if(NOT rc EQUAL 0)
        message(FATAL_ERROR "ar x failed: ${err}")
    endif()

    file(GLOB ctar RELATIVE "${work}" "${work}/control.tar*")
    list(LENGTH ctar n)
    if(NOT n EQUAL 1)
        message(FATAL_ERROR "expected one control.tar.* in ${deb}, found: ${ctar}")
    endif()

    execute_process(COMMAND "${TAR_EXE}" -xf "${work}/${ctar}" -C "${work}/ctl"
        RESULT_VARIABLE rc ERROR_VARIABLE err)
    if(NOT rc EQUAL 0)
        message(FATAL_ERROR "tar extract failed: ${err}")
    endif()

    file(READ "${work}/ctl/control" control)
    if(NOT control MATCHES "(^|\n)Name: ")
        if(NOT control MATCHES "\n$")
            string(APPEND control "\n")
        endif()
        string(APPEND control "Name: ${name}\n")
        file(WRITE "${work}/ctl/control" "${control}")
    endif()

    file(REMOVE "${work}/${ctar}")
    execute_process(COMMAND "${TAR_EXE}" --owner=0 --group=0 --numeric-owner
                -caf "${work}/${ctar}" -C "${work}/ctl" .
        RESULT_VARIABLE rc ERROR_VARIABLE err)
    if(NOT rc EQUAL 0)
        message(FATAL_ERROR "tar create failed: ${err}")
    endif()

    execute_process(COMMAND "${AR_EXE}" r "${deb}" "${ctar}"
        WORKING_DIRECTORY "${work}" RESULT_VARIABLE rc ERROR_VARIABLE err)
    if(NOT rc EQUAL 0)
        message(FATAL_ERROR "ar r failed: ${err}")
    endif()
    file(REMOVE_RECURSE "${work}")
endfunction()

iosvk_make_deb(iosvk "${LIB_VERSION}" "${LIB_DEB}" "iOS-VK")
iosvk_make_deb(iosvk_info "${INFO_VERSION}" "${INFO_DEB}" "iOS-VK Info")