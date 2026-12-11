cmake_minimum_required(VERSION 3.14)

add_subdirectory(../bsp bsp)

include(../bsp/toolchain.cmake)

project(prog2)

enable_language(ASM)
enable_language(C)
enable_language(CXX)

add_executable(prog2.elf)

target_sources(prog2.elf
    PRIVATE
        main.c
)

target_include_directories(prog2.elf
    PRIVATE
    PUBLIC
)

target_link_libraries(prog2.elf
    PRIVATE
        -T "${BspLinkerScript}" -nostdlib
        "${ExtraArchiveLibraries}"
        -Wl,--start-group "${BspLibraryName}" -lc -lstdc++ -lgcc -lm -Wl,--end-group
)

# Create objdump from ELF.
set(objdump prog2.elf.objdump)
add_custom_command(
    OUTPUT "${objdump}"
    DEPENDS prog2.elf
    COMMAND "${ToolchainObjdump}" "${ToolchainObjdumpFlags}" prog2.elf >
            "${objdump}"
    COMMENT "Creating ${objdump}."
    VERBATIM
)
add_custom_target(create-objdump ALL DEPENDS "${objdump}")

# Report space free for stack + heap. Note that the file below is never created
# so the report is always output on build.
set(stack_report_file prog2.elf.stack_report)
add_custom_command(
    OUTPUT "${stack_report_file}"
    DEPENDS prog2.elf
    COMMAND niosv-stack-report -p "${ToolchainPrefix}" prog2.elf
    COMMENT "Reporting memory available for stack + heap in prog2.elf."
    VERBATIM
)
add_custom_target(niosv-stack-report ALL DEPENDS "${stack_report_file}")

# Generate HEX file(s) from prog2.elf using elf2hex tool.
# Note : If ECC Full is enabled, width of 39 is set for NiosV TCM. Otherwise, 32.
add_custom_command(
    OUTPUT "onchip_memory2_0.hex"
    DEPENDS prog2.elf
    COMMAND elf2hex prog2.elf -o onchip_memory2_0.hex -b 0x00000000 -w 32 -e 0x0003FFFF -r 4
    COMMENT "Creating onchip_memory2_0.hex."
    VERBATIM
)
add_custom_command(
    OUTPUT "sdram.hex"
    DEPENDS prog2.elf
    COMMAND elf2hex prog2.elf -o sdram.hex -b 0x08000000 -w 32 -e 0x0BFFFFFF -r 4
    COMMENT "Creating sdram.hex."
    VERBATIM
)
add_custom_target(create-hex ALL DEPENDS "onchip_memory2_0.hex" "sdram.hex")
