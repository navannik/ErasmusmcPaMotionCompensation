#
#  delayAndSumCPU
#
#	 perform delay-and-sum reconstruction to generate beam-formed RF data out of single-element RF data. This
#  file is intended to build a Xocde (mac) project
#
#  Modifications
#      21-feb-2018  JM initial version, adapted from the Windows Cmake
#      22-mar-2018  JM General Cmake file for Windows & Mac (no GPU and no OpenMP)
#
	PROJECT( delayAndSumCPU )
	cmake_minimum_required(VERSION 2.8)

# Visual Studio generator is used
#    - Matlab_ROOT_DIR is set
#    - install and source folder are set
#    - definintion file is required

  IF(CMAKE_GENERATOR STREQUAL "Visual Studio 14 2015 Win64")
    MESSAGE("using Visual Studio 2015 - 64 bits")
    set(Matlab_ROOT_DIR "c:/Program Files/MATLAB/R2017b/")
    set(definition_FILE "u:/My Projects Radboudumc/delayAndSum/c-sources/cpu/delayAndSum_x64.def")
    set(source_DIR "u:/My Projects Radboudumc/delayAndSum/c-sources")
    set(install_DIR "u:/My Projects Radboudumc/delayAndSum/")
  ENDIF(CMAKE_GENERATOR STREQUAL "Visual Studio 14 2015 Win64")

# Xcode generator is used
#    - install and source are set
#    - Matlab_ROOT_DIR ia required

  IF(CMAKE_GENERATOR STREQUAL "Xcode")
    MESSAGE("using Xcocde")
    set(Matlab_ROOT_DIR "/Applications/Matlab.app")
    set(source_DIR "/Users/jan/Dropbox/My Projects Radboudumc/delayAndSum/c-sources")
    set(install_DIR "/Users/jan/Dropbox/My Projects Radboudumc/delayAndSum")
  ENDIF(CMAKE_GENERATOR STREQUAL "Xcode")

# find Matlab

  set(MATLAB_FIND_DEBUG true)
  find_package(Matlab REQUIRED MX_LIBRARY)

#  Define the list of source files

	SET(APPLICATION_SOURCES
		${source_DIR}/delayAndSumCPU.cpp
		${source_DIR}/getScalarParameters.cpp
		${source_DIR}/delayAndSum.h
		${source_DIR}/parmHandlingOnCPU.cpp
		${source_DIR}/delayAndSumBatchOnCPU.cpp
		${source_DIR}/linearArrayElemPositions.cpp
		${source_DIR}/interpCubic.cpp
		${source_DIR}/calcApodAtPoints.cpp
	)

# and create everything for delayAndSum application

	ADD_LIBRARY(delayAndSumCPU MODULE ${definition_FILE} ${APPLICATION_SOURCES})
	SET_TARGET_PROPERTIES(delayAndSumCPU PROPERTIES PREFIX "" SUFFIX .${Matlab_MEX_EXTENSION})
#-jm	SET_TARGET_PROPERTIES(delayAndSumCPU PROPERTIES SUFFIX .${Matlab_MEX_EXTENSION})
	INSTALL(TARGETS delayAndSumCPU DESTINATION ${install_DIR})
	
	INCLUDE_DIRECTORIES(
		${Matlab_INCLUDE_DIRS}
	)

# link libraries for Matlab	
	
	TARGET_LINK_LIBRARIES(delayAndSumCPU
    ${Matlab_MEX_LIBRARY}
    ${Matlab_MX_LIBRARY}
	)
