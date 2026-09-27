//
// ParamHandlingOnGPU
//
//		this routine performs the delay-and-sum algorithm on the CPU. For explanation of parameters
//		see the general layer <delayAndSum.cpp>
//
//	Modifications
//		27-aug-2014		JM	initial version
//

#include "mex.h"
// #include "gpu/mxGPUArray.h"
#include "matrix.h"
#include "math.h"
#include "delayAndSum.h"
#include "cuda_runtime.h"

#define NSAMPLES 10000
#define TDCANGLE 0

#include "linearArrayElemPositions.cuda_kernel"

#ifdef __cplusplus
extern "C"
#endif

bool parmHandlingOnGPU(int nlhs, mxArray *plhs[], int nrhs, const mxArray *prhs[]) {
	
	parmStruct parm;

	// parameter handling

	mwSize nrDimElemData = mxGetNumberOfDimensions(prhs[1]);

	if (nrDimElemData != 2) mexErrMsgTxt("\n error in dimension elemData");
	const mwSize *dimElemData = mxGetDimensions(prhs[1]);
	int nrRow = (int)dimElemData[0];
	int nrElements = (int)dimElemData[1];
	double *elemData = (double *)mxGetData(prhs[1]);

	const mwSize *dimX = mxGetDimensions(prhs[6]);
	const mwSize *dimY = mxGetDimensions(prhs[7]);
	
	double *x = (double *)mxGetData(prhs[6]);
	double *y = (double *)mxGetData(prhs[7]);

	if ((dimX[0] != dimY[0]) || (dimX[1] != dimY[1])) mexErrMsgTxt("\n unequal length of x and y vector. An x and y value should be defined for each samplepoint");
	int totalSamples = (dimX[0]>dimX[1]?(int)dimX[0]:(int)dimX[1]);

	getScalarParameters(&parm,nrElements,nrhs,prhs);

	if ((nrhs>12) && (!mxIsEmpty(prhs[12]))) {
		parm.delayCorrection = (double *)mxGetData(prhs[12]);
		parm.delayCorrectionMemAlloc = false;
	} else {
		parm.delayCorrection = (double *)malloc(nrElements*sizeof(double));
		for (int i=0;i<nrElements;i++) parm.delayCorrection[i] = 0;
		parm.delayCorrectionMemAlloc = true;
	}

	// initialise output

	mwSize nrDimOutput = 1;
	mwSize *dimOutput = (mwSize *)malloc(nrDimOutput * sizeof(mwSize));
	dimOutput[0] = totalSamples;

	plhs[0] = mxCreateNumericArray(nrDimOutput,dimOutput,mxDOUBLE_CLASS,mxREAL);
	plhs[1] = mxCreateNumericArray(nrDimOutput,dimOutput,mxDOUBLE_CLASS,mxREAL);
	
	double *rfData = (double *)mxGetData(plhs[0]);
	double *outOfRange = (double *)mxGetData(plhs[1]);

	// initialise the GPU

	int selDevice = mxGetScalar(prhs[0])-1;
	cudaError_t err = cudaSetDevice(selDevice);
	if (err != cudaSuccess) mexErrMsgTxt(cudaGetErrorString(err));

	float *dummy = NULL;
	err = cudaMalloc((void **)&dummy,1);
	if (err != cudaSuccess) mexErrMsgTxt(cudaGetErrorString(err));
	cudaFree(dummy);

	double *devXelem;
	double *devYelem;

	err = cudaMalloc((void **)&devXelem,nrElements*sizeof(double));
	if (err != cudaSuccess) mexErrMsgTxt(cudaGetErrorString(err));
    err = cudaMalloc((void **)&devYelem,nrElements*sizeof(double));
	if (err != cudaSuccess) mexErrMsgTxt(cudaGetErrorString(err));

	devLinearArrayElementPositions<<<nrElements,1>>>(devXelem,devYelem,parm.pitch,nrElements,TDCANGLE);

	// and peform the beam-forming. This is done in blocks to prevent memory problems. 

	for (int iBatch=0; iBatch<totalSamples ; iBatch += NSAMPLES) {
		int nrSamples = (((iBatch+NSAMPLES)<totalSamples)?NSAMPLES:(totalSamples-iBatch));
		delayAndSumBatchOnGPU(elemData,nrRow,nrElements,x+iBatch,y+iBatch,devXelem,devYelem,rfData+iBatch,outOfRange+iBatch,&parm,nrSamples);
	}

	// done, clean stuff etc and perform check

	double sumOutOfRange = 0.0;
	for (int i=0;i<totalSamples;i++) sumOutOfRange += outOfRange[i];
	if (sumOutOfRange > 0.0) mexWarnMsgTxt("some points were not constructed properly");

	if (parm.delayCorrectionMemAlloc) free(parm.delayCorrection);
	if (dimOutput != NULL) free(dimOutput);
	
	cudaFree(devXelem);
  cudaFree(devYelem);

	return true;
} 



	