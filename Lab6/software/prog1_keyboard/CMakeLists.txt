cmake_minimum_required(VERSION 3.14)

add_subdirectory(../bsp bsp)

include(../bsp/toolchain.cmake)

project(prog1)

enable_language(ASM)
enable_language(C)
enable_language(CXX)

add_executable(prog1.elf)

target_sources(prog1.elf
    PRIVATE
        main.c
)

target_include_directories(prog1.elf
    PRIVATE
    PUBLIC
)

target_link_libraries(prog1.elf
    PRIVATE
        -T "${BspLinkerScript}" -nostdlib
        "${ExtraArchiveLibraries}"
        -Wl,--start-group "${BspLibraryName}" -lc -lstdc++ -lgcc -lm -Wl,--end-group
)

# Create objdump from ELF.
set(objdump prog1.elf.objdump)
add_custom_command(
    OUTPUT "${objdump}"
    DEPENDS prog1.elf
    COMMAND "${ToolchainObjdump}" "${ToolchainObjdumpFlags}" prog1.elf >
            "${objdump}"
    COMMENT "Creating ${objdump}."
    VERBATIM
)
add_custom_target(create-objdump ALL DEPENDS "${objdump}")

# Report space free for stack + heap. Note that the file below is never created
# so the report is always output on build.
set(stack_report_file prog1.elf.stack_report)
add_custom_command(
    OUTPUT "${stack_report_file}"
    DEPENDS prog1.elf
    COMMAND niosv-stack-report -p "${ToolchainPrefix}" prog1.elf
    COMMENT "Reporting memory available for stack + heap in prog1.elf."
    VERBATIM
)
add_custom_target(niosv-stack-report ALL DEPENDS "${stack_report_file}")

# Generate HEX file(s) from prog1.elf using elf2hex tool.
# Note : If ECC Full is enabled, width of 39 is set for NiosV TCM. Otherwise, 32.
add_custom_command(
    OUTPUT "onchip_memory2_0.hex"
    DEPENDS prog1.elf
    COMMAND elf2hex prog1.elf -o onchip_memory2_0.hex -b 0x00000000 -w 32 -e 0x0003FFFF -r 4
    COMMENT "Creating onchip_memory2_0.hex."
    VERBATIM
)
add_custom_command(
    OUTPUT "sdram.hex"
    DEPENDS prog1.elf
    COMMAND elf2hex prog1.elf -o sdram.hex -b 0x08000000 -w 32 -e 0x0BFFFFFF -r 4
    COMMENT "Creating sdram.hex."
    VERBATIM
)
add_custom_target(create-hex ALL DEPENDS "onchip_memory2_0.hex" "sdram.hex")
