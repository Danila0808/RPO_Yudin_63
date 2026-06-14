# Install script for directory: /Users/bogdanbarabanov/work/6_sem/RPO/lab4 /LR23/terminal_native/libs/libnfc/examples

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

if(CMAKE_INSTALL_COMPONENT STREQUAL "examples" OR NOT CMAKE_INSTALL_COMPONENT)
  file(INSTALL DESTINATION "${CMAKE_INSTALL_PREFIX}/bin" TYPE EXECUTABLE FILES "/Users/bogdanbarabanov/work/6_sem/RPO/lab4 /LR23/terminal_native/build/libnfc-cmake/examples/nfc-anticol")
  if(EXISTS "$ENV{DESTDIR}${CMAKE_INSTALL_PREFIX}/bin/nfc-anticol" AND
     NOT IS_SYMLINK "$ENV{DESTDIR}${CMAKE_INSTALL_PREFIX}/bin/nfc-anticol")
    execute_process(COMMAND /usr/bin/install_name_tool
      -delete_rpath "/opt/homebrew/Cellar/libusb-compat/0.1.9/lib"
      -delete_rpath "/Users/bogdanbarabanov/work/6_sem/RPO/lab4 /LR23/terminal_native/build/libnfc-cmake/libnfc"
      "$ENV{DESTDIR}${CMAKE_INSTALL_PREFIX}/bin/nfc-anticol")
    if(CMAKE_INSTALL_DO_STRIP)
      execute_process(COMMAND "/usr/bin/strip" -u -r "$ENV{DESTDIR}${CMAKE_INSTALL_PREFIX}/bin/nfc-anticol")
    endif()
  endif()
endif()

if(CMAKE_INSTALL_COMPONENT STREQUAL "examples" OR NOT CMAKE_INSTALL_COMPONENT)
  file(INSTALL DESTINATION "${CMAKE_INSTALL_PREFIX}/bin" TYPE EXECUTABLE FILES "/Users/bogdanbarabanov/work/6_sem/RPO/lab4 /LR23/terminal_native/build/libnfc-cmake/examples/nfc-dep-initiator")
  if(EXISTS "$ENV{DESTDIR}${CMAKE_INSTALL_PREFIX}/bin/nfc-dep-initiator" AND
     NOT IS_SYMLINK "$ENV{DESTDIR}${CMAKE_INSTALL_PREFIX}/bin/nfc-dep-initiator")
    execute_process(COMMAND /usr/bin/install_name_tool
      -delete_rpath "/opt/homebrew/Cellar/libusb-compat/0.1.9/lib"
      -delete_rpath "/Users/bogdanbarabanov/work/6_sem/RPO/lab4 /LR23/terminal_native/build/libnfc-cmake/libnfc"
      "$ENV{DESTDIR}${CMAKE_INSTALL_PREFIX}/bin/nfc-dep-initiator")
    if(CMAKE_INSTALL_DO_STRIP)
      execute_process(COMMAND "/usr/bin/strip" -u -r "$ENV{DESTDIR}${CMAKE_INSTALL_PREFIX}/bin/nfc-dep-initiator")
    endif()
  endif()
endif()

if(CMAKE_INSTALL_COMPONENT STREQUAL "examples" OR NOT CMAKE_INSTALL_COMPONENT)
  file(INSTALL DESTINATION "${CMAKE_INSTALL_PREFIX}/bin" TYPE EXECUTABLE FILES "/Users/bogdanbarabanov/work/6_sem/RPO/lab4 /LR23/terminal_native/build/libnfc-cmake/examples/nfc-dep-target")
  if(EXISTS "$ENV{DESTDIR}${CMAKE_INSTALL_PREFIX}/bin/nfc-dep-target" AND
     NOT IS_SYMLINK "$ENV{DESTDIR}${CMAKE_INSTALL_PREFIX}/bin/nfc-dep-target")
    execute_process(COMMAND /usr/bin/install_name_tool
      -delete_rpath "/opt/homebrew/Cellar/libusb-compat/0.1.9/lib"
      -delete_rpath "/Users/bogdanbarabanov/work/6_sem/RPO/lab4 /LR23/terminal_native/build/libnfc-cmake/libnfc"
      "$ENV{DESTDIR}${CMAKE_INSTALL_PREFIX}/bin/nfc-dep-target")
    if(CMAKE_INSTALL_DO_STRIP)
      execute_process(COMMAND "/usr/bin/strip" -u -r "$ENV{DESTDIR}${CMAKE_INSTALL_PREFIX}/bin/nfc-dep-target")
    endif()
  endif()
endif()

if(CMAKE_INSTALL_COMPONENT STREQUAL "examples" OR NOT CMAKE_INSTALL_COMPONENT)
  file(INSTALL DESTINATION "${CMAKE_INSTALL_PREFIX}/bin" TYPE EXECUTABLE FILES "/Users/bogdanbarabanov/work/6_sem/RPO/lab4 /LR23/terminal_native/build/libnfc-cmake/examples/nfc-emulate-forum-tag2")
  if(EXISTS "$ENV{DESTDIR}${CMAKE_INSTALL_PREFIX}/bin/nfc-emulate-forum-tag2" AND
     NOT IS_SYMLINK "$ENV{DESTDIR}${CMAKE_INSTALL_PREFIX}/bin/nfc-emulate-forum-tag2")
    execute_process(COMMAND /usr/bin/install_name_tool
      -delete_rpath "/opt/homebrew/Cellar/libusb-compat/0.1.9/lib"
      -delete_rpath "/Users/bogdanbarabanov/work/6_sem/RPO/lab4 /LR23/terminal_native/build/libnfc-cmake/libnfc"
      "$ENV{DESTDIR}${CMAKE_INSTALL_PREFIX}/bin/nfc-emulate-forum-tag2")
    if(CMAKE_INSTALL_DO_STRIP)
      execute_process(COMMAND "/usr/bin/strip" -u -r "$ENV{DESTDIR}${CMAKE_INSTALL_PREFIX}/bin/nfc-emulate-forum-tag2")
    endif()
  endif()
endif()

if(CMAKE_INSTALL_COMPONENT STREQUAL "examples" OR NOT CMAKE_INSTALL_COMPONENT)
  file(INSTALL DESTINATION "${CMAKE_INSTALL_PREFIX}/bin" TYPE EXECUTABLE FILES "/Users/bogdanbarabanov/work/6_sem/RPO/lab4 /LR23/terminal_native/build/libnfc-cmake/examples/nfc-emulate-tag")
  if(EXISTS "$ENV{DESTDIR}${CMAKE_INSTALL_PREFIX}/bin/nfc-emulate-tag" AND
     NOT IS_SYMLINK "$ENV{DESTDIR}${CMAKE_INSTALL_PREFIX}/bin/nfc-emulate-tag")
    execute_process(COMMAND /usr/bin/install_name_tool
      -delete_rpath "/opt/homebrew/Cellar/libusb-compat/0.1.9/lib"
      -delete_rpath "/Users/bogdanbarabanov/work/6_sem/RPO/lab4 /LR23/terminal_native/build/libnfc-cmake/libnfc"
      "$ENV{DESTDIR}${CMAKE_INSTALL_PREFIX}/bin/nfc-emulate-tag")
    if(CMAKE_INSTALL_DO_STRIP)
      execute_process(COMMAND "/usr/bin/strip" -u -r "$ENV{DESTDIR}${CMAKE_INSTALL_PREFIX}/bin/nfc-emulate-tag")
    endif()
  endif()
endif()

if(CMAKE_INSTALL_COMPONENT STREQUAL "examples" OR NOT CMAKE_INSTALL_COMPONENT)
  file(INSTALL DESTINATION "${CMAKE_INSTALL_PREFIX}/bin" TYPE EXECUTABLE FILES "/Users/bogdanbarabanov/work/6_sem/RPO/lab4 /LR23/terminal_native/build/libnfc-cmake/examples/nfc-emulate-uid")
  if(EXISTS "$ENV{DESTDIR}${CMAKE_INSTALL_PREFIX}/bin/nfc-emulate-uid" AND
     NOT IS_SYMLINK "$ENV{DESTDIR}${CMAKE_INSTALL_PREFIX}/bin/nfc-emulate-uid")
    execute_process(COMMAND /usr/bin/install_name_tool
      -delete_rpath "/opt/homebrew/Cellar/libusb-compat/0.1.9/lib"
      -delete_rpath "/Users/bogdanbarabanov/work/6_sem/RPO/lab4 /LR23/terminal_native/build/libnfc-cmake/libnfc"
      "$ENV{DESTDIR}${CMAKE_INSTALL_PREFIX}/bin/nfc-emulate-uid")
    if(CMAKE_INSTALL_DO_STRIP)
      execute_process(COMMAND "/usr/bin/strip" -u -r "$ENV{DESTDIR}${CMAKE_INSTALL_PREFIX}/bin/nfc-emulate-uid")
    endif()
  endif()
endif()

if(CMAKE_INSTALL_COMPONENT STREQUAL "examples" OR NOT CMAKE_INSTALL_COMPONENT)
  file(INSTALL DESTINATION "${CMAKE_INSTALL_PREFIX}/bin" TYPE EXECUTABLE FILES "/Users/bogdanbarabanov/work/6_sem/RPO/lab4 /LR23/terminal_native/build/libnfc-cmake/examples/nfc-mfsetuid")
  if(EXISTS "$ENV{DESTDIR}${CMAKE_INSTALL_PREFIX}/bin/nfc-mfsetuid" AND
     NOT IS_SYMLINK "$ENV{DESTDIR}${CMAKE_INSTALL_PREFIX}/bin/nfc-mfsetuid")
    execute_process(COMMAND /usr/bin/install_name_tool
      -delete_rpath "/opt/homebrew/Cellar/libusb-compat/0.1.9/lib"
      -delete_rpath "/Users/bogdanbarabanov/work/6_sem/RPO/lab4 /LR23/terminal_native/build/libnfc-cmake/libnfc"
      "$ENV{DESTDIR}${CMAKE_INSTALL_PREFIX}/bin/nfc-mfsetuid")
    if(CMAKE_INSTALL_DO_STRIP)
      execute_process(COMMAND "/usr/bin/strip" -u -r "$ENV{DESTDIR}${CMAKE_INSTALL_PREFIX}/bin/nfc-mfsetuid")
    endif()
  endif()
endif()

if(CMAKE_INSTALL_COMPONENT STREQUAL "examples" OR NOT CMAKE_INSTALL_COMPONENT)
  file(INSTALL DESTINATION "${CMAKE_INSTALL_PREFIX}/bin" TYPE EXECUTABLE FILES "/Users/bogdanbarabanov/work/6_sem/RPO/lab4 /LR23/terminal_native/build/libnfc-cmake/examples/nfc-poll")
  if(EXISTS "$ENV{DESTDIR}${CMAKE_INSTALL_PREFIX}/bin/nfc-poll" AND
     NOT IS_SYMLINK "$ENV{DESTDIR}${CMAKE_INSTALL_PREFIX}/bin/nfc-poll")
    execute_process(COMMAND /usr/bin/install_name_tool
      -delete_rpath "/opt/homebrew/Cellar/libusb-compat/0.1.9/lib"
      -delete_rpath "/Users/bogdanbarabanov/work/6_sem/RPO/lab4 /LR23/terminal_native/build/libnfc-cmake/libnfc"
      "$ENV{DESTDIR}${CMAKE_INSTALL_PREFIX}/bin/nfc-poll")
    if(CMAKE_INSTALL_DO_STRIP)
      execute_process(COMMAND "/usr/bin/strip" -u -r "$ENV{DESTDIR}${CMAKE_INSTALL_PREFIX}/bin/nfc-poll")
    endif()
  endif()
endif()

if(CMAKE_INSTALL_COMPONENT STREQUAL "examples" OR NOT CMAKE_INSTALL_COMPONENT)
  file(INSTALL DESTINATION "${CMAKE_INSTALL_PREFIX}/bin" TYPE EXECUTABLE FILES "/Users/bogdanbarabanov/work/6_sem/RPO/lab4 /LR23/terminal_native/build/libnfc-cmake/examples/nfc-relay")
  if(EXISTS "$ENV{DESTDIR}${CMAKE_INSTALL_PREFIX}/bin/nfc-relay" AND
     NOT IS_SYMLINK "$ENV{DESTDIR}${CMAKE_INSTALL_PREFIX}/bin/nfc-relay")
    execute_process(COMMAND /usr/bin/install_name_tool
      -delete_rpath "/opt/homebrew/Cellar/libusb-compat/0.1.9/lib"
      -delete_rpath "/Users/bogdanbarabanov/work/6_sem/RPO/lab4 /LR23/terminal_native/build/libnfc-cmake/libnfc"
      "$ENV{DESTDIR}${CMAKE_INSTALL_PREFIX}/bin/nfc-relay")
    if(CMAKE_INSTALL_DO_STRIP)
      execute_process(COMMAND "/usr/bin/strip" -u -r "$ENV{DESTDIR}${CMAKE_INSTALL_PREFIX}/bin/nfc-relay")
    endif()
  endif()
endif()

if(CMAKE_INSTALL_COMPONENT STREQUAL "examples" OR NOT CMAKE_INSTALL_COMPONENT)
  file(INSTALL DESTINATION "${CMAKE_INSTALL_PREFIX}/bin" TYPE EXECUTABLE FILES "/Users/bogdanbarabanov/work/6_sem/RPO/lab4 /LR23/terminal_native/build/libnfc-cmake/examples/pn53x-diagnose")
  if(EXISTS "$ENV{DESTDIR}${CMAKE_INSTALL_PREFIX}/bin/pn53x-diagnose" AND
     NOT IS_SYMLINK "$ENV{DESTDIR}${CMAKE_INSTALL_PREFIX}/bin/pn53x-diagnose")
    execute_process(COMMAND /usr/bin/install_name_tool
      -delete_rpath "/opt/homebrew/Cellar/libusb-compat/0.1.9/lib"
      -delete_rpath "/Users/bogdanbarabanov/work/6_sem/RPO/lab4 /LR23/terminal_native/build/libnfc-cmake/libnfc"
      "$ENV{DESTDIR}${CMAKE_INSTALL_PREFIX}/bin/pn53x-diagnose")
    if(CMAKE_INSTALL_DO_STRIP)
      execute_process(COMMAND "/usr/bin/strip" -u -r "$ENV{DESTDIR}${CMAKE_INSTALL_PREFIX}/bin/pn53x-diagnose")
    endif()
  endif()
endif()

if(CMAKE_INSTALL_COMPONENT STREQUAL "examples" OR NOT CMAKE_INSTALL_COMPONENT)
  file(INSTALL DESTINATION "${CMAKE_INSTALL_PREFIX}/bin" TYPE EXECUTABLE FILES "/Users/bogdanbarabanov/work/6_sem/RPO/lab4 /LR23/terminal_native/build/libnfc-cmake/examples/pn53x-sam")
  if(EXISTS "$ENV{DESTDIR}${CMAKE_INSTALL_PREFIX}/bin/pn53x-sam" AND
     NOT IS_SYMLINK "$ENV{DESTDIR}${CMAKE_INSTALL_PREFIX}/bin/pn53x-sam")
    execute_process(COMMAND /usr/bin/install_name_tool
      -delete_rpath "/opt/homebrew/Cellar/libusb-compat/0.1.9/lib"
      -delete_rpath "/Users/bogdanbarabanov/work/6_sem/RPO/lab4 /LR23/terminal_native/build/libnfc-cmake/libnfc"
      "$ENV{DESTDIR}${CMAKE_INSTALL_PREFIX}/bin/pn53x-sam")
    if(CMAKE_INSTALL_DO_STRIP)
      execute_process(COMMAND "/usr/bin/strip" -u -r "$ENV{DESTDIR}${CMAKE_INSTALL_PREFIX}/bin/pn53x-sam")
    endif()
  endif()
endif()

if(CMAKE_INSTALL_COMPONENT STREQUAL "examples" OR NOT CMAKE_INSTALL_COMPONENT)
  file(INSTALL DESTINATION "${CMAKE_INSTALL_PREFIX}/bin" TYPE EXECUTABLE FILES "/Users/bogdanbarabanov/work/6_sem/RPO/lab4 /LR23/terminal_native/build/libnfc-cmake/examples/pn53x-tamashell")
  if(EXISTS "$ENV{DESTDIR}${CMAKE_INSTALL_PREFIX}/bin/pn53x-tamashell" AND
     NOT IS_SYMLINK "$ENV{DESTDIR}${CMAKE_INSTALL_PREFIX}/bin/pn53x-tamashell")
    execute_process(COMMAND /usr/bin/install_name_tool
      -delete_rpath "/opt/homebrew/Cellar/libusb-compat/0.1.9/lib"
      -delete_rpath "/Users/bogdanbarabanov/work/6_sem/RPO/lab4 /LR23/terminal_native/build/libnfc-cmake/libnfc"
      "$ENV{DESTDIR}${CMAKE_INSTALL_PREFIX}/bin/pn53x-tamashell")
    if(CMAKE_INSTALL_DO_STRIP)
      execute_process(COMMAND "/usr/bin/strip" -u -r "$ENV{DESTDIR}${CMAKE_INSTALL_PREFIX}/bin/pn53x-tamashell")
    endif()
  endif()
endif()

if(CMAKE_INSTALL_COMPONENT STREQUAL "manuals" OR NOT CMAKE_INSTALL_COMPONENT)
  file(INSTALL DESTINATION "${CMAKE_INSTALL_PREFIX}/share/man/man1" TYPE FILE FILES
    "/Users/bogdanbarabanov/work/6_sem/RPO/lab4 /LR23/terminal_native/libs/libnfc/examples/nfc-anticol.1"
    "/Users/bogdanbarabanov/work/6_sem/RPO/lab4 /LR23/terminal_native/libs/libnfc/examples/nfc-dep-initiator.1"
    "/Users/bogdanbarabanov/work/6_sem/RPO/lab4 /LR23/terminal_native/libs/libnfc/examples/nfc-dep-target.1"
    "/Users/bogdanbarabanov/work/6_sem/RPO/lab4 /LR23/terminal_native/libs/libnfc/examples/nfc-emulate-forum-tag2.1"
    "/Users/bogdanbarabanov/work/6_sem/RPO/lab4 /LR23/terminal_native/libs/libnfc/examples/nfc-emulate-tag.1"
    "/Users/bogdanbarabanov/work/6_sem/RPO/lab4 /LR23/terminal_native/libs/libnfc/examples/nfc-emulate-uid.1"
    "/Users/bogdanbarabanov/work/6_sem/RPO/lab4 /LR23/terminal_native/libs/libnfc/examples/nfc-mfsetuid.1"
    "/Users/bogdanbarabanov/work/6_sem/RPO/lab4 /LR23/terminal_native/libs/libnfc/examples/nfc-poll.1"
    "/Users/bogdanbarabanov/work/6_sem/RPO/lab4 /LR23/terminal_native/libs/libnfc/examples/nfc-relay.1"
    "/Users/bogdanbarabanov/work/6_sem/RPO/lab4 /LR23/terminal_native/libs/libnfc/examples/pn53x-diagnose.1"
    "/Users/bogdanbarabanov/work/6_sem/RPO/lab4 /LR23/terminal_native/libs/libnfc/examples/pn53x-sam.1"
    "/Users/bogdanbarabanov/work/6_sem/RPO/lab4 /LR23/terminal_native/libs/libnfc/examples/pn53x-tamashell.1"
    )
endif()

string(REPLACE ";" "\n" CMAKE_INSTALL_MANIFEST_CONTENT
       "${CMAKE_INSTALL_MANIFEST_FILES}")
if(CMAKE_INSTALL_LOCAL_ONLY)
  file(WRITE "/Users/bogdanbarabanov/work/6_sem/RPO/lab4 /LR23/terminal_native/build/libnfc-cmake/examples/install_local_manifest.txt"
     "${CMAKE_INSTALL_MANIFEST_CONTENT}")
endif()
