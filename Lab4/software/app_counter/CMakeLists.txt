cmake_minimum_required(VERSION 3.14)

add_subdirectory(../bsp bsp)

include(../bsp/toolchain.cmake)

project(app_counter)

enable_language(ASM)
enable_language(C)
enable_language(CXX)

add_executable(app_counter.elf)

target_sources(app_counter.elf
    PRIVATE
        main.c
)

target_include_directories(app_counter.elf
    PRIVATE
    PUBLIC
)

target_link_libraries(app_counter.elf
    PRIVATE
        -T "${BspLinkerScript}" -nostdlib
        "${ExtraArchiveLibraries}"
        -Wl,--start-group "${BspLibraryName}" -lc -lstdc++ -lgcc -lm -Wl,--end-group
)

# Create objdump from ELF.
set(objdump app_counter.elf.objdump)
add_custom_command(
    OUTPUT "${objdump}"
    DEPENDS app_counter.elf
    COMMAND "${ToolchainObjdump}" "${ToolchainObjdumpFlags}" app_counter.elf >
            "${objdump}"
    COMMENT "Creating ${objdump}."
    VERBATIM
)
add_custom_target(create-objdump ALL DEPENDS "${objdump}")

# Report space free for stack + heap. Note that the file below is never created
# so the report is always output on build.
set(stack_report_file app_counter.elf.stack_report)
add_custom_command(
    OUTPUT "${stack_report_file}"
    DEPENDS app_counter.elf
    COMMAND niosv-stack-report -p "${ToolchainPrefix}" app_counter.elf
    COMMENT "Reporting memory available for stack + heap in app_counter.elf."
    VERBATIM
)
add_custom_target(niosv-stack-report ALL DEPENDS "${stack_report_file}")

# Generate HEX file(s) from app_counter.elf using elf2hex tool.
# Note : If ECC Full is enabled, width of 39 is set for NiosV TCM. Otherwise, 32.
add_custom_command(
    OUTPUT "onchip_memory2_0.hex"
    DEPENDS app_counter.elf
    COMMAND elf2hex app_counter.elf -o onchip_memory2_0.hex -b 0x00000000 -w 32 -e 0x0003FFFF -r 4
    COMMENT "Creating onchip_memory2_0.hex."
    VERBATIM
)
add_custom_target(create-hex ALL DEPENDS "onchip_memory2_0.hex")
