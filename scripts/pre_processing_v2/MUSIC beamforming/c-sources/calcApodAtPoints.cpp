//
// calcApodAtPoints
//
//		determines the apodizationValue at (a) certain coordinate(s) given information about the size
//    and shape of the apodization function
//
//		inputs
//			- xCoor									: x-coordinate fo the point(s) to calculate teh apdo value for
//			- nrCoor								: number of coordinates
//			- apodizatioNSize						: size of the apodization function
//			- apodizationStartCoor					: coordinate of left-most point of the apodization function
//			- apodFunction							: shape of the apodization function
//															:    1 = rectwin, 2 = hanning, 3 = hamming, other = hanning^2
//			- apodPercentage						: percentual part of original full-shaped hamming or hanning window to be
//													: used for the apodization
//			- apodRange								: additional limit which causes all values at a certain distance from the
//													: apodization function center to be overwritten by zeroes
//		output
//			apodValues								: values of the apodization function at coordinates, memory must be allocated
//													: by the calling program
//
//	Modifications
//			28-aug-2014		JM		initial version
//          21-feb-2018     JM      fabs used instead of abs

#include <math.h>
#include "mex.h"
#include "delayAndSum.h"

double calcApodAtPoints(double xCoor,double apodizationSize, double apodizationStartCoor, int apodFunction, double apodPercentage,double apodRange) {

	double apodValue = 0.0f;
	double apodWinLength = apodizationSize / (apodPercentage/100);
	double x = xCoor-apodizationStartCoor+0.5*(apodWinLength-apodizationSize);			// distance with respect to left size of full apodization window
	
	// depending on the chosen window
	switch (apodFunction) {

		case 1:																	// rectangle window
			apodValue = 1.0;
			break;
		
		case 2:																	// Hanning window (comparable with Matlab function <hann.m>			x = xCoor-apodizationStartCoor+0.5*(apodWinLength-apodizationSize);			// distance with respect to left size of full apodization window
			apodValue = (0.5 - 0.5 *cos(2*PI*x/apodWinLength));
			break;

		case 3:																	// Hamming window (comparable with Matlab function <hann.m>
			apodValue = (0.54 - 0.46*cos(2*PI*x/apodWinLength));
			break;

		default :																// hanning^2			x = xCoor-apodizationStartCoor+0.5*(apodWinLength-apodizationSize);			// distance with respect to left size of full apodization window
			apodValue = (0.5 * (1-cos(2*PI*x/apodWinLength))) * (0.5 * (1-cos(2*PI*x/apodWinLength)));
			break;
	}

	// distance to center of apodization function, Center x around apodfunction center
	// Set apodvalues for points at a distance from the center of the apodization function that is larger than the value specified by apodRange to zero
	
	double xCenter = 0.5*apodWinLength-x; 
	if ((fabs(xCenter)-apodRange) > (2.0 * mxGetEps())) apodValue = 0.0;

	return apodValue;

}