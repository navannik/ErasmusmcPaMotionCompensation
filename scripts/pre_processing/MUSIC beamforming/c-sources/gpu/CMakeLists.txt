#
# Cmake file for delayAndSumGPU
#
#  delayAndSumGPU
#
#  perform delay-and-sum reconstruction to generate beam-formed RF data out of single-element RF data
#  Modifications
#
#   26-aug-14 JM  initial version
#   10-sep-14 JM  openMP added
#   08-okt-14 JM  seperate GPU version created, CUDA libs not available
#   19-feb-18 JM  adapted for Visual Studio 15 and Cuda version V9.1

	PROJECT( delayAndSumGPU )
	cmake_minimum_required(VERSION 2.8)

# it's a CUDA project, so load CUDA and set some compiler flags

	find_package(CUDA)
		if(NOT_CUDA_FOUND)
		message("CUDA is not found on this computer")
	endif(NOT_CUDA_FOUND)

#jm	- set(CUDA_NVCC_FLAGS "-arch=sm_20")											# doubles supported (sm = 20 needed for musicGPUserver
	set(CUDA_VERBOSE_BUILD OFF)		

# settings dependend on generator

IF(CMAKE_GENERATOR STREQUAL "Visual Studio 14 2015 Win64")
	MESSAGE("using Visual Studio 2015 - 64 bits")
	SET(matlab_INCLUDE_DIR "C:/Program Files/MATLAB/R2016b/extern/include")	
	SET(matlab_LIBRARY_DIR "C:/Program Files/MATLAB/R2016b/extern/lib/win64/microsoft")	
	SET(matlab_EXTENSION mexw64)
	SET(definition_FILE "delayAndSum_x64.def")
ENDIF(CMAKE_GENERATOR STREQUAL "Visual Studio 14 2015 Win64")

# we set the openMP flag, this should be done by the find package module, but it seems
# this is ommited

#jm - set(CMAKE_CXX_FLAGS_RELEASE "${CMAKE_CXX_FLAGS_RELEASE} /openmp")
#jm	- set(CMAKE_CXX_FLAGS_DEBUG "${CMAKE_CXX_FLAGS_DEBUG} /openmp")
#jm	- set(CMAKE_C_FLAGS_RELEASE "${CMAKE_CXX_FLAGS_RELEASE} /openmp")
#jm	- set(CMAKE_C_FLAGS_DEBUG "${CMAKE_CXX_FLAGS_DEBUG} /openmp")

# set the source, include and binary and install folders

	SET(source_DIR "U:/My Projects Radboudumc/delayAndSum/c-sources")
	SET(install_DIR "U:/My Projects Radboudumc/delayAndSum")
	set(CUDA_DIR "U:/My Projects Radboudumc/delayAndSum/c-sources")	

#  Define the list of source files

	SET(APPLICATION_SOURCES
		${source_DIR}/delayAndSumGPU.cpp
		${source_DIR}/getScalarParameters.cpp
		${source_DIR}/delayAndSum.h
  )
	
	set(CUDA_SOURCES
		${CUDA_DIR}/parmHandlingOnGPU.cu
		${CUDA_DIR}/delayAndSumBatchOnGPU.cu
		${CUDA_DIR}/linearArrayElemPositions.cuda_kernel
		${CUDA_DIR}/interpCubic.cuda_kernel
		${CUDA_DIR}/calcPathLength.cuda_kernel
		${CUDA_DIR}/calcApodAtPoints.cuda_kernel
		${CUDA_DIR}/updateRFdata.cuda_kernel
		${CUDA_DIR}/updateOutOfRange.cuda_kernel
	)		
	
# cuda must include <gpu/mxGPUArray.h>, so set the include directory

	CUDA_INCLUDE_DIRECTORIES(
		${SOURCE_DIR} 
		${matlab_INCLUDE_DIR}
		${matlabGPU_INCLUDE_DIR}
  )

	LINK_DIRECTORIES(${matlab_LIBRARY_DIR})

# and create everything for delayAndSum application

	CUDA_ADD_LIBRARY(delayAndSumGPU MODULE ${definition_FILE} ${APPLICATION_SOURCES} ${CUDA_SOURCES})
	SET_TARGET_PROPERTIES(delayAndSumGPU PROPERTIES SUFFIX .${matlab_EXTENSION})
	INSTALL(TARGETS delayAndSumGPU DESTINATION ${install_DIR})
	
	INCLUDE_DIRECTORIES(
		${matlab_INCLUDE_DIR} 
	)

# link libraries for Matlab	
	
	TARGET_LINK_LIBRARIES(delayAndSumGPU

		libmat.lib
		libmex.lib
		libmx.lib
	)