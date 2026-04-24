cmake_minimum_required(VERSION 3.16)

project(Interface VERSION 0.1 LANGUAGES CXX)

set(CMAKE_CXX_STANDARD_REQUIRED ON)

# 1. AJOUT DE 'Multimedia' ICI POUR TROUVER LE MODULE
find_package(Qt6 REQUIRED COMPONENTS Quick Multimedia)

qt_standard_project_setup(REQUIRES 6.8)

qt_add_executable(appInterface
    main.cpp
    gamemanager.cpp
    gamemanager.h
    ball.cpp
    ball.h
    vectorn.cpp
    vectorn.h
    cue.cpp
    cue.h
    gamestate.h
    physicsengine.cpp
    physicsengine.h
    table.cpp
    table.h
    ressources.qrc
)

qt_add_qml_module(appInterface
    URI Interface
    QML_FILES
        Main.qml
)

# Qt for iOS sets MACOSX_BUNDLE_GUI_IDENTIFIER automatically since Qt 6.1.
# If you are developing for iOS or macOS you should consider setting an
# explicit, fixed bundle identifier manually though.
set_target_properties(appInterface PROPERTIES
#   MACOSX_BUNDLE_GUI_IDENTIFIER com.example.appInterface
    MACOSX_BUNDLE_BUNDLE_VERSION ${PROJECT_VERSION}
    MACOSX_BUNDLE_SHORT_VERSION_STRING ${PROJECT_VERSION_MAJOR}.${PROJECT_VERSION_MINOR}
    MACOSX_BUNDLE TRUE
    WIN32_EXECUTABLE TRUE
)

# 2. AJOUT DE 'Qt6::Multimedia' ICI POUR LIER LA BIBLIOTHÈQUE AU JEU
target_link_libraries(appInterface
    PRIVATE 
        Qt6::Quick
        Qt6::Multimedia
)

include(GNUInstallDirs)
install(TARGETS appInterface
    BUNDLE DESTINATION .
    LIBRARY DESTINATION ${CMAKE_INSTALL_LIBDIR}
    RUNTIME DESTINATION ${CMAKE_INSTALL_BINDIR}
)

file(COPY "${CMAKE_CURRENT_SOURCE_DIR}/sounds" DESTINATION "${CMAKE_CURRENT_BINARY_DIR}")