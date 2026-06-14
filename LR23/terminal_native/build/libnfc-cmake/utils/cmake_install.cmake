# Install script for directory: /Users/bogdanbarabanov/work/6_sem/RPO/lab4 /LR23/terminal_native/libs/libnfc/utils

# Set the install prefix
if(NOT DEFINED CMAKE_INSTALL_PREFIX)
  set(CMAKE_INSTALL_PREFIX "/Users/bogdanbarabanov/work/6_sem/RPO/lab4 /LR23/terminal_native/vendor/libnfc")
endif()
string(REGEX REPLACE "/$" "" CMAKE_INSTALL_PREFIX "${CMAKE_INSTALL_PREFIX}")

# Set the install configuration name.
if(NOT DEFINED CMAKE_INSTALL_CONFIG_NAME)
  if(BUILD_TYPE)
    string(REGEX REPLACE "^[^A-Za-z0-9_]+" ""
           CMAKE_INSTALL_CONFIG_NAME "${BUILD_TYPE}")
  else()
    set(CMAKE_INSTALL_CONFIG_NAME "Release")
  endif()
  message(STATUS "Install configuration: \"${CMAKE_INSTALL_CONFIG_NAME}\"")
endif()

# Set the component getting installed.
if(NOT CMAKE_INSTALL_COMPONENT)
  if(COMPONENT)
    message(STATUS "Install component: \"${COMPONENT}\"")
    set(CMAKE_INSTALL_COMPONENT "${COMPONENT}")
  else()
    set(CMAKE_INSTALL_COMPONENT)
  endif()
endif()

# Is this installation the result of a crosscompile?
if(NOT DEFINED CMAKE_CROSSCOMPILING)
  set(CMAKE_CROSSCOMPILING "FALSE")
endif()

# Set path to fallback-tool for dependency-resolution.
if(NOT DEFINED CMAKE_OBJDUMP)
  set(CMAKE_OBJDUMP "/usr/bin/objdump")
endif()

if(CMAKE_INSTALL_COMPONENT STREQUAL "utils" OR NOT CMAKE_INSTALL_COMPONENT)
  file(INSTALL DESTINATION "${CMAKE_INSTALL_PREFIX}/bin" TYPE EXECUTABLE FILES "/Users/bogdanbarabanov/work/6_sem/RPO/lab4 /LR23/terminal_native/build/libnfc-cmake/utils/nfc-barcode")
  if(EXISTS "$ENV{DESTDIR}${CMAKE_INSTALL_PREFIX}/bin/nfc-barcode" AND
     NOT IS_SYMLINK "$ENV{DESTDIR}${CMAKE_INSTALL_PREFIX}/bin/nfc-barcode")
    execute_process(COMMAND /usr/bin/install_name_tool
      -delete_rpath "/opt/homebrew/Cellar/libusb-compat/0.1.9/lib"
      -delete_rpath "/Users/bogdanbarabanov/work/6_sem/RPO/lab4 /LR23/terminal_native/build/libnfc-cmake/libnfc"
      "$ENV{DESTDIR}${CMAKE_INSTALL_PREFIX}/bin/nfc-barcode")
    if(CMAKE_INSTALL_DO_STRIP)
      execute_process(COMMAND "/usr/bin/strip" -u -r "$ENV{DESTDIR}${CMAKE_INSTALL_PREFIX}/bin/nfc-barcode")
    endif()
  endif()
endif()

if(CMAKE_INSTALL_COMPONENT STREQUAL "utils" OR NOT CMAKE_INSTALL_COMPONENT)
  file(INSTALL DESTINATION "${CMAKE_INSTALL_PREFIX}/bin" TYPE EXECUTABLE FILES "/Users/bogdanbarabanov/work/6_sem/RPO/lab4 /LR23/terminal_native/build/libnfc-cmake/utils/nfc-emulate-forum-tag4")
  if(EXISTS "$ENV{DESTDIR}${CMAKE_INSTALL_PREFIX}/bin/nfc-emulate-forum-tag4" AND
     NOT IS_SYMLINK "$ENV{DESTDIR}${CMAKE_INSTALL_PREFIX}/bin/nfc-emulate-forum-tag4")
    execute_process(COMMAND /usr/bin/install_name_tool
      -delete_rpath "/opt/homebrew/Cellar/libusb-compat/0.1.9/lib"
      -delete_rpath "/Users/bogdanbarabanov/work/6_sem/RPO/lab4 /LR23/terminal_native/build/libnfc-cmake/libnfc"
      "$ENV{DESTDIR}${CMAKE_INSTALL_PREFIX}/bin/nfc-emulate-forum-tag4")
    if(CMAKE_INSTALL_DO_STRIP)
      execute_process(COMMAND "/usr/bin/strip" -u -r "$ENV{DESTDIR}${CMAKE_INSTALL_PREFIX}/bin/nfc-emulate-forum-tag4")
    endif()
  endif()
endif()

if(CMAKE_INSTALL_COMPONENT STREQUAL "utils" OR NOT CMAKE_INSTALL_COMPONENT)
  file(INSTALL DESTINATION "${CMAKE_INSTALL_PREFIX}/bin" TYPE EXECUTABLE FILES "/Users/bogdanbarabanov/work/6_sem/RPO/lab4 /LR23/terminal_native/build/libnfc-cmake/utils/nfc-jewel")
  if(EXISTS "$ENV{DESTDIR}${CMAKE_INSTALL_PREFIX}/bin/nfc-jewel" AND
     NOT IS_SYMLINK "$ENV{DESTDIR}${CMAKE_INSTALL_PREFIX}/bin/nfc-jewel")
    execute_process(COMMAND /usr/bin/install_name_tool
      -delete_rpath "/opt/homebrew/Cellar/libusb-compat/0.1.9/lib"
      -delete_rpath "/Users/bogdanbarabanov/work/6_sem/RPO/lab4 /LR23/terminal_native/build/libnfc-cmake/libnfc"
      "$ENV{DESTDIR}${CMAKE_INSTALL_PREFIX}/bin/nfc-jewel")
    if(CMAKE_INSTALL_DO_STRIP)
      execute_process(COMMAND "/usr/bin/strip" -u -r "$ENV{DESTDIR}${CMAKE_INSTALL_PREFIX}/bin/nfc-jewel")
    endif()
  endif()
endif()

if(CMAKE_INSTALL_COMPONENT STREQUAL "utils" OR NOT CMAKE_INSTALL_COMPONENT)
  file(INSTALL DESTINATION "${CMAKE_INSTALL_PREFIX}/bin" TYPE EXECUTABLE FILES "/Users/bogdanbarabanov/work/6_sem/RPO/lab4 /LR23/terminal_native/build/libnfc-cmake/utils/nfc-list")
  if(EXISTS "$ENV{DESTDIR}${CMAKE_INSTALL_PREFIX}/bin/nfc-list" AND
     NOT IS_SYMLINK "$ENV{DESTDIR}${CMAKE_INSTALL_PREFIX}/bin/nfc-list")
    execute_process(COMMAND /usr/bin/install_name_tool
      -delete_rpath "/opt/homebrew/Cellar/libusb-compat/0.1.9/lib"
      -delete_rpath "/Users/bogdanbarabanov/work/6_sem/RPO/lab4 /LR23/terminal_native/build/libnfc-cmake/libnfc"
      "$ENV{DESTDIR}${CMAKE_INSTALL_PREFIX}/bin/nfc-list")
    if(CMAKE_INSTALL_DO_STRIP)
      execute_process(COMMAND "/usr/bin/strip" -u -r "$ENV{DESTDIR}${CMAKE_INSTALL_PREFIX}/bin/nfc-list")
    endif()
  endif()
endif()

if(CMAKE_INSTALL_COMPONENT STREQUAL "utils" OR NOT CMAKE_INSTALL_COMPONENT)
  file(INSTALL DESTINATION "${CMAKE_INSTALL_PREFIX}/bin" TYPE EXECUTABLE FILES "/Users/bogdanbarabanov/work/6_sem/RPO/lab4 /LR23/terminal_native/build/libnfc-cmake/utils/nfc-mfclassic")
  if(EXISTS "$ENV{DESTDIR}${CMAKE_INSTALL_PREFIX}/bin/nfc-mfclassic" AND
     NOT IS_SYMLINK "$ENV{DESTDIR}${CMAKE_INSTALL_PREFIX}/bin/nfc-mfclassic")
    execute_process(COMMAND /usr/bin/install_name_tool
      -delete_rpath "/opt/homebrew/Cellar/libusb-compat/0.1.9/lib"
      -delete_rpath "/Users/bogdanbarabanov/work/6_sem/RPO/lab4 /LR23/terminal_native/build/libnfc-cmake/libnfc"
      "$ENV{DESTDIR}${CMAKE_INSTALL_PREFIX}/bin/nfc-mfclassic")
    if(CMAKE_INSTALL_DO_STRIP)
      execute_process(COMMAND "/usr/bin/strip" -u -r "$ENV{DESTDIR}${CMAKE_INSTALL_PREFIX}/bin/nfc-mfclassic")
    endif()
  endif()
endif()

if(CMAKE_INSTALL_COMPONENT STREQUAL "utils" OR NOT CMAKE_INSTALL_COMPONENT)
  file(INSTALL DESTINATION "${CMAKE_INSTALL_PREFIX}/bin" TYPE EXECUTABLE FILES "/Users/bogdanbarabanov/work/6_sem/RPO/lab4 /LR23/terminal_native/build/libnfc-cmake/utils/nfc-mfultralight")
  if(EXISTS "$ENV{DESTDIR}${CMAKE_INSTALL_PREFIX}/bin/nfc-mfultralight" AND
     NOT IS_SYMLINK "$ENV{DESTDIR}${CMAKE_INSTALL_PREFIX}/bin/nfc-mfultralight")
    execute_process(COMMAND /usr/bin/install_name_tool
      -delete_rpath "/opt/homebrew/Cellar/libusb-compat/0.1.9/lib"
      -delete_rpath "/Users/bogdanbarabanov/work/6_sem/RPO/lab4 /LR23/terminal_native/build/libnfc-cmake/libnfc"
      "$ENV{DESTDIR}${CMAKE_INSTALL_PREFIX}/bin/nfc-mfultralight")
    if(CMAKE_INSTALL_DO_STRIP)
      execute_process(COMMAND "/usr/bin/strip" -u -r "$ENV{DESTDIR}${CMAKE_INSTALL_PREFIX}/bin/nfc-mfultralight")
    endif()
  endif()
endif()

if(CMAKE_INSTALL_COMPONENT STREQUAL "utils" OR NOT CMAKE_INSTALL_COMPONENT)
  file(INSTALL DESTINATION "${CMAKE_INSTALL_PREFIX}/bin" TYPE EXECUTABLE FILES "/Users/bogdanbarabanov/work/6_sem/RPO/lab4 /LR23/terminal_native/build/libnfc-cmake/utils/nfc-read-forum-tag3")
  if(EXISTS "$ENV{DESTDIR}${CMAKE_INSTALL_PREFIX}/bin/nfc-read-forum-tag3" AND
     NOT IS_SYMLINK "$ENV{DESTDIR}${CMAKE_INSTALL_PREFIX}/bin/nfc-read-forum-tag3")
    execute_process(COMMAND /usr/bin/install_name_tool
      -delete_rpath "/opt/homebrew/Cellar/libusb-compat/0.1.9/lib"
      -delete_rpath "/Users/bogdanbarabanov/work/6_sem/RPO/lab4 /LR23/terminal_native/build/libnfc-cmake/libnfc"
      "$ENV{DESTDIR}${CMAKE_INSTALL_PREFIX}/bin/nfc-read-forum-tag3")
    if(CMAKE_INSTALL_DO_STRIP)
      execute_process(COMMAND "/usr/bin/strip" -u -r "$ENV{DESTDIR}${CMAKE_INSTALL_PREFIX}/bin/nfc-read-forum-tag3")
    endif()
  endif()
endif()

if(CMAKE_INSTALL_COMPONENT STREQUAL "utils" OR NOT CMAKE_INSTALL_COMPONENT)
  file(INSTALL DESTINATION "${CMAKE_INSTALL_PREFIX}/bin" TYPE EXECUTABLE FILES "/Users/bogdanbarabanov/work/6_sem/RPO/lab4 /LR23/terminal_native/build/libnfc-cmake/utils/nfc-relay-picc")
  if(EXISTS "$ENV{DESTDIR}${CMAKE_INSTALL_PREFIX}/bin/nfc-relay-picc" AND
     NOT IS_SYMLINK "$ENV{DESTDIR}${CMAKE_INSTALL_PREFIX}/bin/nfc-relay-picc")
    execute_process(COMMAND /usr/bin/install_name_tool
      -delete_rpath "/opt/homebrew/Cellar/libusb-compat/0.1.9/lib"
      -delete_rpath "/Users/bogdanbarabanov/work/6_sem/RPO/lab4 /LR23/terminal_native/build/libnfc-cmake/libnfc"
      "$ENV{DESTDIR}${CMAKE_INSTALL_PREFIX}/bin/nfc-relay-picc")
    if(CMAKE_INSTALL_DO_STRIP)
      execute_process(COMMAND "/usr/bin/strip" -u -r "$ENV{DESTDIR}${CMAKE_INSTALL_PREFIX}/bin/nfc-relay-picc")
    endif()
  endif()
endif()

if(CMAKE_INSTALL_COMPONENT STREQUAL "utils" OR NOT CMAKE_INSTALL_COMPONENT)
  file(INSTALL DESTINATION "${CMAKE_INSTALL_PREFIX}/bin" TYPE EXECUTABLE FILES "/Users/bogdanbarabanov/work/6_sem/RPO/lab4 /LR23/terminal_native/build/libnfc-cmake/utils/nfc-scan-device")
  if(EXISTS "$ENV{DESTDIR}${CMAKE_INSTALL_PREFIX}/bin/nfc-scan-device" AND
     NOT IS_SYMLINK "$ENV{DESTDIR}${CMAKE_INSTALL_PREFIX}/bin/nfc-scan-device")
    execute_process(COMMAND /usr/bin/install_name_tool
      -delete_rpath "/opt/homebrew/Cellar/libusb-compat/0.1.9/lib"
      -delete_rpath "/Users/bogdanbarabanov/work/6_sem/RPO/lab4 /LR23/terminal_native/build/libnfc-cmake/libnfc"
      "$ENV{DESTDIR}${CMAKE_INSTALL_PREFIX}/bin/nfc-scan-device")
    if(CMAKE_INSTALL_DO_STRIP)
      execute_process(COMMAND "/usr/bin/strip" -u -r "$ENV{DESTDIR}${CMAKE_INSTALL_PREFIX}/bin/nfc-scan-device")
    endif()
  endif()
endif()

if(CMAKE_INSTALL_COMPONENT STREQUAL "manuals" OR NOT CMAKE_INSTALL_COMPONENT)
  file(INSTALL DESTINATION "${CMAKE_INSTALL_PREFIX}/share/man/man1" TYPE FILE FILES
    "/Users/bogdanbarabanov/work/6_sem/RPO/lab4 /LR23/terminal_native/libs/libnfc/utils/nfc-barcode.1"
    "/Users/bogdanbarabanov/work/6_sem/RPO/lab4 /LR23/terminal_native/libs/libnfc/utils/nfc-emulate-forum-tag4.1"
    "/Users/bogdanbarabanov/work/6_sem/RPO/lab4 /LR23/terminal_native/libs/libnfc/utils/nfc-jewel.1"
    "/Users/bogdanbarabanov/work/6_sem/RPO/lab4 /LR23/terminal_native/libs/libnfc/utils/nfc-list.1"
    "/Users/bogdanbarabanov/work/6_sem/RPO/lab4 /LR23/terminal_native/libs/libnfc/utils/nfc-mfclassic.1"
    "/Users/bogdanbarabanov/work/6_sem/RPO/lab4 /LR23/terminal_native/libs/libnfc/utils/nfc-mfultralight.1"
    "/Users/bogdanbarabanov/work/6_sem/RPO/lab4 /LR23/terminal_native/libs/libnfc/utils/nfc-read-forum-tag3.1"
    "/Users/bogdanbarabanov/work/6_sem/RPO/lab4 /LR23/terminal_native/libs/libnfc/utils/nfc-relay-picc.1"
    "/Users/bogdanbarabanov/work/6_sem/RPO/lab4 /LR23/terminal_native/libs/libnfc/utils/nfc-scan-device.1"
    )
endif()

string(REPLACE ";" "\n" CMAKE_INSTALL_MANIFEST_CONTENT
       "${CMAKE_INSTALL_MANIFEST_FILES}")
if(CMAKE_INSTALL_LOCAL_ONLY)
  file(WRITE "/Users/bogdanbarabanov/work/6_sem/RPO/lab4 /LR23/terminal_native/build/libnfc-cmake/utils/install_local_manifest.txt"
     "${CMAKE_INSTALL_MANIFEST_CONTENT}")
endif()
