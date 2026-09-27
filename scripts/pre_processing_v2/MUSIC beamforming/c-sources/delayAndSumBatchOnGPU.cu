//
// delayAndSumBatchOnGPU
//
//		this routine performs the delay-and-sum algorithm for a number of samples
//
//  Modifications
//         02-okt-2014  JM  now makes use of fast summing in <updateRFdata> and <updateOutofRange>

#include "delayAndSum.h"
#include "math.h"
#include "cuda_runtime.h"

// include the CUDA kernels"

#include "initApodization.cuda_kernel"
#include "calcPathLength.cuda_kernel"
#include "calcApodAtPoints.cuda_kernel"
#include "interpCubic.cuda_kernel"
#include "updateRFData.cuda_kernel"
#include "updateOutOfRange.cuda_kernel"

#ifdef __cplusplus
extern "C"
#endif

void delayAndSumBatchOnGPU(const double *elemData, int nrRow, int nrElements, const double *x, const double *y, double *devXelem, double *devYelem, double *rfData, double *outOfRange, const parmStruct *parm, int nSamples) { 

	double PATHTOSAMPLESFACTOR = parm->fs/parm->c;
	cudaError_t err;

	// allocate and copy data to the GPU

	double *devElemData = NULL;
	err = cudaMalloc((void **)&devElemData,nrRow*nrElements*sizeof(double));
	if (err != 0) mexErrMsgTxt("\n unable to allocate memory on the GPU");
	err = cudaMemcpy(devElemData,elemData,nrRow*nrElements*sizeof(double),cudaMemcpyHostToDevice);

	double *devX = NULL;
	err = cudaMalloc((void **)&devX,nSamples*sizeof(double));
	if (err != 0) mexErrMsgTxt("\n unable to allocate memory on the GPU");
	err = cudaMemcpy(devX,x,nSamples*sizeof(double),cudaMemcpyHostToDevice);

	double *devY = NULL;
	err = cudaMalloc((void **)&devY,nSamples*sizeof(double));
	if (err != 0) mexErrMsgTxt("\n unable to allocate memory on the GPU");
	err = cudaMemcpy(devY,y,nSamples*sizeof(double),cudaMemcpyHostToDevice);

	double *devDelayCorrection = NULL;
	err = cudaMalloc((void **)&devDelayCorrection,nrElements*sizeof(double));
	if (err != 0) mexErrMsgTxt("\n unable to allocate memory on the GPU");
	err = cudaMemcpy(devDelayCorrection,parm->delayCorrection,nrElements*sizeof(double),cudaMemcpyHostToDevice);

	// initialise on the GPU

	double *devApertureWidth = NULL;
	err = cudaMalloc((void **)&devApertureWidth,nSamples*sizeof(double));
	if (err != 0) mexErrMsgTxt("\n unable to allocate memory on the GPU");	

	double *devApodizationStart = NULL;
	err = cudaMalloc((void **)&devApodizationStart,nSamples*sizeof(double));
	if (err != 0) mexErrMsgTxt("\n unable to allocate memory on the GPU");

	double *devNewApertureHalfWidth = NULL;
	err = cudaMalloc((void **)&devNewApertureHalfWidth,nSamples*sizeof(double));
	if (err != 0) mexErrMsgTxt("\n unable to allocate memory on the GPU");	
	
	double xElemNul;
	err = cudaMemcpy(&xElemNul,devXelem,sizeof(double),cudaMemcpyDeviceToHost);

	devInitApodization<<<nSamples,1>>>(devApertureWidth,devApodizationStart,devNewApertureHalfWidth,
		devX,devY,xElemNul,
		parm->rAngle,parm->pitch,parm->fNumber,parm->firstRecvElement,parm->lastRecvElement,parm->symAperture,
		nSamples);

	// calculate the total travel length (receive and transmit) for each elemenet and each samples

	double *devPathLengthSamples = NULL;
	err = cudaMalloc((void **)&devPathLengthSamples,nSamples*nrElements*sizeof(double));
	if (err != 0) mexErrMsgTxt("\n unable to allocate memory on the GPU");

	double *devOutOfRange = NULL;
	err = cudaMalloc((void **)&devOutOfRange,nSamples*nrElements*sizeof(double));
	if (err != 0) mexErrMsgTxt("\n unable to allocate memory on the GPU");

	devCalcPathLength<<<nSamples,nrElements>>>(devPathLengthSamples,devOutOfRange,devX,devY,devXelem,devYelem,devDelayCorrection,
										parm->tAngle,parm->c,PATHTOSAMPLESFACTOR,nrRow,nSamples,parm->firstRecvElement-1,parm->lastRecvElement-1);

	// and calculate the ApodValues, needed for the degree the elements contributes to the RFdata

	double *devApodValues = NULL;
	err = cudaMalloc((void **)&devApodValues,nSamples*nrElements*sizeof(double));
	if (err != 0) mexErrMsgTxt("\n unable to allocate memory on the GPU");	
	
	devCalcApodAtPoints<<<nSamples,nrElements>>>(devApodValues,devXelem,devApertureWidth,devApodizationStart,parm->apodFunction,
									parm->apodPercent,devNewApertureHalfWidth,nSamples,parm->firstRecvElement-1,parm->lastRecvElement-1);	

	// determine the values of the element data at the calculated subsample points by spline interpolation. Input is <elemData>, the data
	// is interpolated on the new subsample positions defined by all samples

	double *devElemContribution = NULL;
	err = cudaMalloc((void **)&devElemContribution,nSamples*nrElements*sizeof(double));
	if (err != 0) mexErrMsgTxt("\n unable to allocate memory on the GPU");

	devInterpCubic<<<nSamples,nrElements>>>(devElemContribution,devElemData,nrRow,devPathLengthSamples,nSamples,parm->firstRecvElement-1,parm->lastRecvElement-1);
	
	// and calculate the RF values, using the degree the point contributes given the apodization parameters
	// update the out of range values

	double *devRFdata = NULL;
	err = cudaMalloc((void **)&devRFdata,nSamples*sizeof(double));
	if (err != 0) mexErrMsgTxt("\n unable to allocate memory on the GPU");

  	int nElements = (parm->lastRecvElement-parm->firstRecvElement);
	int sizeBlock = 0;
	if (nElements < 512) sizeBlock = 512;
	if (nElements < 128) sizeBlock = 256;
	if (nElements <  64) sizeBlock = 128;
	if (nElements <  32) sizeBlock =  64;
	if (nElements <  16) sizeBlock =  32;

	devUpdateRFdata<<<nSamples,sizeBlock,sizeBlock*sizeof(double)>>>(devRFdata,devElemContribution,devApodValues,nSamples,parm->firstRecvElement-1,parm->lastRecvElement-1);
	devUpdateOutOfRange<<<nSamples,sizeBlock,sizeBlock*sizeof(double)>>>(devOutOfRange,nSamples,parm->firstRecvElement-1,parm->lastRecvElement-1);

	// copy RFdata and OutOfRange to CPU and done release the memory

	err = cudaMemcpy(rfData,devRFdata,nSamples*sizeof(double),cudaMemcpyDeviceToHost);
	err = cudaMemcpy(outOfRange,devOutOfRange,nSamples*sizeof(double),cudaMemcpyDeviceToHost);

	err = cudaFree(devRFdata);
	err = cudaFree(devOutOfRange);
	err = cudaFree(devElemContribution);

	err = cudaFree(devDelayCorrection);
	err = cudaFree(devApodValues);
	err = cudaFree(devPathLengthSamples);
	err = cudaFree(devElemData); 
	err = cudaFree(devNewApertureHalfWidth);
	err = cudaFree(devApodizationStart);
	err = cudaFree(devApertureWidth);
	err = cudaFree(devY);
	err = cudaFree(devX);

}