//
// delayAndSum.h
//
//		this is the general header file for the <delayAndSum> routines. It works for both the CPU as well
//		the GPU version
//
// Modifications
//			27-aug-2014		JM		initial version

#include "mex.h"

#ifdef __cplusplus
extern "C" {
#endif

// parameter structure (should be defined once)

#ifndef _DELAY_AND_SUM
#define _DELAY_AND_SUM

#define PI       3.14159265358979323846

struct parmStruct {
	double tAngle;
	double pitch;
	double fs;
	double c;
	double rAngle;
	double fNumber;
	int apodFunction;
	double apodPercent;
	double *delayCorrection;
	bool delayCorrectionMemAlloc;
	int firstRecvElement; 
	int lastRecvElement; 
	int symAperture;
};


// general functions 

void linearArrayElementPositions(double *x, double *y, double pitch, int numElems, double tAngle);
double calcApodAtPoints(double xCoor,double apodizationSize, double apodizatioNStartCoor, int apodFunction,double apodPercentage,double apodRange);
void interpCubic(double *p, const double *pF, const int m, const double *pY, const int numElem);
void writeToMatlabFile(const char *filename, double *data,int nrRow,int nrCol);
void getScalarParameters(parmStruct *parm,int nElem,int nrhs, const mxArray *prhs[]);

// specific CPU functions

bool parmHandlingOnCPU(int nlhs, mxArray *plhs[], int nrhs, const mxArray *prhs[]);
void delayAndSumBatchOnCPU(const double *elemData, int nRow, int nElements,const double *x, const double *y, double *xElem, double *yElem, double *rfData, double *outOfRange, const parmStruct *parm, int nSamples);

// and specific GPU function

bool parmHandlingOnGPU(int nlhs, mxArray *plhs[], int nrhs, const mxArray *prhs[]);
void delayAndSumBatchOnGPU(const double *elemData, int nRow, int nElements,const double *x, const double *y, double *xElem, double *yElem, double *rfData, double *outOfRange, const parmStruct *parm, int nSamples);

#endif

#ifdef __cplusplus
}
#endif
