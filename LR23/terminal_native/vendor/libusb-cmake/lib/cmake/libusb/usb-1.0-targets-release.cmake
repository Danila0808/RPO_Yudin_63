#----------------------------------------------------------------
# Generated CMake target import file for configuration "Release".
#----------------------------------------------------------------

# Commands may need to know the format version.
set(CMAKE_IMPORT_FILE_VERSION 1)

# Import target "libusb::usb-1.0" for configuration "Release"
set_property(TARGET libusb::usb-1.0 APPEND PROPERTY IMPORTED_CONFIGURATIONS RELEASE)
set_target_properties(libusb::usb-1.0 PROPERTIES
  IMPORTED_LOCATION_RELEASE "${_IMPORT_PREFIX}/lib/libusb-1.0.dylib"
  IMPORTED_SONAME_RELEASE "@rpath/libusb-1.0.dylib"
  )

list(APPEND _cmake_import_check_targets libusb::usb-1.0 )
list(APPEND _cmake_import_check_files_for_libusb::usb-1.0 "${_IMPORT_PREFIX}/lib/libusb-1.0.dylib" )

# Commands beyond this point should not need to know the version.
set(CMAKE_IMPORT_FILE_VERSION)
