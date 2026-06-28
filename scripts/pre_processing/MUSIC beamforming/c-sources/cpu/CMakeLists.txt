#
#  delayAndSumCPU
#
#		perform delay-and-sum reconstruction to generate beam-formed RF data out of single-element RF data
#  Modifications
#
#   26-aug-14 JM  initial version
#   10-sep-14 JM  openMP added
#   08-okt-14 JM  seperate CPU version created, CUDA libs not available
#   21-feb-18 JM  adapted for new version of Matlab & VS compiler, Xcode support added

	PROJECT( delayAndSumCPU )
	cmake_minimum_required(VERSION 2.8)

# openMP

	find_package(openMP REQUIRED)

# settings dependend on generator

  IF(CMAKE_GENERATOR STREQUAL "Visual Studio 14 2015 Win64")
	  MESSAGE("using Visual Studio 14 - 64 bits")
	  SET(matlab_INCLUDE_DIR "C:/Program Files/MATLAB/R2016b/extern/include")	
	  SET(matlab_LIBRARY_DIR "C:/Program Files/MATLAB/R2016b/extern/lib/win64/microsoft")	
	  SET(matlab_EXTENSION mexw64)
	  SET(definition_FILE "delayAndSum_x64.def")
  ENDIF(CMAKE_GENERATOR STREQUAL "Visual Studio 14 2015 Win64")

# we set the openMP flag, this should be done by the find package module, but it seems
# this is ommited

	set(CMAKE_CXX_FLAGS_RELEASE "${CMAKE_CXX_FLAGS_RELEASE} /openmp")
	set(CMAKE_CXX_FLAGS_DEBUG "${CMAKE_CXX_FLAGS_DEBUG} /openmp")
	set(CMAKE_C_FLAGS_RELEASE "${CMAKE_CXX_FLAGS_RELEASE} /openmp")
	set(CMAKE_C_FLAGS_DEBUG "${CMAKE_CXX_FLAGS_DEBUG} /openmp")

# set the source, include and binary and install folders

	SET(source_DIR "U:/My Projects Radboudumc/delayAndSum/c-sources")
	SET(install_DIR "U:/My Projects Radboudumc/delayAndSum/")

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
	
	LINK_DIRECTORIES(${matlab_LIBRARY_DIR})

# and create everything for delayAndSum application

	ADD_LIBRARY(delayAndSumCPU MODULE ${definition_FILE} ${APPLICATION_SOURCES})
	SET_TARGET_PROPERTIES(delayAndSumCPU PROPERTIES SUFFIX .${matlab_EXTENSION})
	INSTALL(TARGETS delayAndSumCPU DESTINATION ${install_DIR})
	
	INCLUDE_DIRECTORIES(
		${matlab_INCLUDE_DIR} 
	)

# link libraries for Matlab	
	
	TARGET_LINK_LIBRARIES(delayAndSumCPU
		libmat.lib
		libmex.lib
		libmx.lib
	)