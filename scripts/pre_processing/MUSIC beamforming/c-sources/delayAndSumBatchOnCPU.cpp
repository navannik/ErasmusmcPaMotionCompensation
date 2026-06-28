//
// delayAndSumBatchOnCPU
//
//		this routine performs the delay-and-sum algorithm for a number of samples

#include <stdlib.h>
#include <math.h>
#include "delayAndSum.h"

#ifdef __cplusplus
extern "C"
#endif

// round function doesn;t exist in Visual Studio so it's created here

int myRound(double x) {return int(x>0?x+0.5:x-0.5); } 

void delayAndSumBatchOnCPU(const double *elemData, int nrRow, int nrElements, const double *x, const double *y, double *xElem, double *yElem, double *rfData, double *outOfRange, const parmStruct *parm, int nSamples) { 
	
	double PATHTOSAMPLESFACTOR = parm->fs/parm->c;
	
	// allocate some memory

	double *tPathLength = (double *)malloc(nSamples*sizeof(double));
	double *rPathLength = (double *)malloc(nSamples*sizeof(double));
	double *pathLengthSamples = (double *)malloc(nSamples*sizeof(double));
	double *elemContribution = (double *)malloc(nSamples*sizeof(double));
	double *apertureWidth = (double *)malloc(nSamples*sizeof(double));
	double *apodizationStart = (double *)malloc(nSamples*sizeof(double));
	double *newApertureHalfWidth = (double *)malloc(nSamples*sizeof(double));

	// initalisation

	for (int iSample=0;iSample<nSamples;iSample++) {
	
		double apodizationCenter = x[iSample]+tan(parm->rAngle)*y[iSample];
		apertureWidth[iSample] = sqrt((x[iSample]-apodizationCenter)*(x[iSample]-apodizationCenter)+(y[iSample]*y[iSample])) / parm->fNumber;
		if (apertureWidth[iSample]/parm->pitch < 1.0) apertureWidth[iSample] = parm->pitch;
		
		apodizationStart[iSample] = apodizationCenter - apertureWidth[iSample]/2.0;
		
		// apertureHalfWidth has to be recalculated only for the image points where apod-problems at borders
		// of active transducer were corrected for. Start & End elements were reassigned so the width of the
		// aperture has changed. Here the exact widht is calculated

		double apodizationCenterInElements = (apodizationCenter-xElem[0])/parm->pitch+1;
		int apodizationStartElem = myRound((apodizationStart[iSample]-xElem[0])/parm->pitch)+1;
		int apodizationEndElem = myRound((apodizationCenter+apertureWidth[iSample]/2.0-xElem[0])/parm->pitch)+1;
			
		bool exceedLeftBorder = (apodizationStartElem < parm->firstRecvElement);
		bool exceedRightBorder (apodizationEndElem > parm->lastRecvElement);

		if (exceedLeftBorder) apodizationStartElem = parm->firstRecvElement;
		if (exceedRightBorder) apodizationEndElem = parm->lastRecvElement;

		if (parm->symAperture) {
			if (exceedRightBorder) apodizationStartElem = myRound(2*apodizationCenterInElements-parm->lastRecvElement);
			if (exceedLeftBorder) apodizationEndElem = myRound(2*apodizationCenterInElements-parm->firstRecvElement);
		}	
				
		newApertureHalfWidth[iSample] = apertureWidth[iSample]/2.0;
		if (exceedLeftBorder || exceedRightBorder) {
			newApertureHalfWidth[iSample] = ((apodizationCenterInElements-apodizationStartElem)>(apodizationEndElem-apodizationCenterInElements)?(apodizationCenterInElements-apodizationStartElem):(apodizationEndElem-apodizationCenterInElements));
			newApertureHalfWidth[iSample] *= parm->pitch;
		}
			
		// travel distance towards a certain point from transmit for plane wat = shortest distance
		// at <tAngle> from transducer footplate to point, because plane wave is transmitted simulataneously
		// for all point

		tPathLength[iSample] = sin(parm->tAngle)*x[iSample]-cos(parm->tAngle)*y[iSample];
	}

 	// element loop, because, we use 1 indexed in Matlab, the firest and the last element should be 
	// decremented by one

	for (int elem = parm->firstRecvElement-1;elem<=parm->lastRecvElement-1;elem++) {
	
		// calculate receive travel length of pulse to point, the total travel length (transmit + receive) en the 
		// number of samples for this total pathlength
		// also check if it's out of Range

		for (int iSample = 0;iSample<nSamples;iSample++) {
			rPathLength[iSample] = sqrt((x[iSample]-xElem[elem])*(x[iSample]-xElem[elem]) + (y[iSample]-yElem[elem])* (y[iSample]-yElem[elem]));
			pathLengthSamples[iSample] = (rPathLength[iSample]+tPathLength[iSample]-parm->delayCorrection[elem]*parm->c) * PATHTOSAMPLESFACTOR + 1;
			outOfRange[iSample] = outOfRange[iSample] || (pathLengthSamples[iSample]>nrRow) || (pathLengthSamples[iSample]<1);
		}

		// determine the values of the element data at the calculated subsample points by spline interpolation. Input is <elemData>, the data
		// is interpolated on the new subsample positions defined by all samples

		interpCubic(elemContribution,elemData+elem*nrRow,nrRow,pathLengthSamples,nSamples);
		
		// and determine the degree the element contributes to the point, given the apodization parameters

		for (int iSample=0;iSample<nSamples;iSample++) {
			double apodValue = calcApodAtPoints(xElem[elem],apertureWidth[iSample],apodizationStart[iSample],parm->apodFunction,parm->apodPercent,newApertureHalfWidth[iSample]);
			rfData[iSample] += elemContribution[iSample] * apodValue;
		}
	}

	// done release the memory

	if (newApertureHalfWidth != NULL) free(newApertureHalfWidth);
	if (apodizationStart != NULL) free(apodizationStart);
	if (apertureWidth != NULL) free(apertureWidth);
	if (elemContribution != NULL) free(elemContribution);
	if (pathLengthSamples != NULL) free(pathLengthSamples);
	if (rPathLength != NULL) free(rPathLength);
	if (tPathLength != NULL) free(tPathLength);

}


