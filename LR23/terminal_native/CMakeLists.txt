cmake_minimum_required(VERSION 3.16)

project(mifare_terminal C)

set(CMAKE_C_STANDARD 11)
set(CMAKE_C_STANDARD_REQUIRED ON)
set(CMAKE_POSITION_INDEPENDENT_CODE ON)

set(VENDOR_DIR "${CMAKE_CURRENT_SOURCE_DIR}/vendor")
set(LIBNFC_ROOT "${VENDOR_DIR}/libnfc")
set(LIBUSB_CMAKE_ROOT "${VENDOR_DIR}/libusb-cmake")

add_library(vendor_nfc SHARED IMPORTED GLOBAL)
set_target_properties(vendor_nfc PROPERTIES
  IMPORTED_LOCATION "${LIBNFC_ROOT}/lib/libnfc.dylib"
  INTERFACE_INCLUDE_DIRECTORIES "${LIBNFC_ROOT}/include"
)

add_library(vendor_libusb SHARED IMPORTED GLOBAL)
set_target_properties(vendor_libusb PROPERTIES
  IMPORTED_LOCATION "${LIBUSB_CMAKE_ROOT}/lib/libusb-1.0.dylib"
  INTERFACE_INCLUDE_DIRECTORIES "${LIBUSB_CMAKE_ROOT}/include/libusb-1.0"
)

add_library(mifare_terminal SHARED
  src/mifare_terminal.c
  libs/libnfc/utils/mifare.c
)

target_include_directories(mifare_terminal
  PUBLIC
    "${CMAKE_CURRENT_SOURCE_DIR}/include"
  PRIVATE
    "${CMAKE_CURRENT_SOURCE_DIR}/libs/libnfc/utils"
)

target_link_libraries(mifare_terminal
  PRIVATE
    vendor_nfc
    vendor_libusb
)

add_executable(mt-cli
  src/mt_cli.c
)

target_link_libraries(mt-cli
  PRIVATE
    mifare_terminal
)

set(_terminal_rpath
  "${LIBNFC_ROOT}/lib"
  "${LIBUSB_CMAKE_ROOT}/lib"
)

set_target_properties(mifare_terminal mt-cli PROPERTIES
  BUILD_RPATH "${_terminal_rpath}"
  INSTALL_RPATH "@loader_path/../vendor/libnfc/lib;@loader_path/../vendor/libusb-cmake/lib"
)
