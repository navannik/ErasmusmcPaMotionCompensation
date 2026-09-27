//
// linearArrayElementPositions
//
//		determines the x and y-positions of the elements on a transducer
//
//		NB : the center of the transducer is always at x=0,y=0
//
//		parameters
//				- x					: output vector with x-coordinates, allocated in main
//				- y					: output vector with y-coordinates, allocated in main
//				- pitch			: element pitch of transducer ([m]);
//        - numElems	: number of elements for transducer
//				- tAngle    : transmitting angle in radians
//

#include "delayAndSum.h"
#include <math.h>

void linearArrayElementPositions(double *x, double *y, double pitch, int numElems, double tAngle) {

	// calculate the start position

	double startElem = ((numElems % 2)?(-1.0*(numElems/2)):(-1.0*(numElems/2.0)+0.5));
	double zeroX = 0.0;
	
	for (int ipos=0;ipos<numElems;ipos++) {
		zeroX = (startElem + ipos) * pitch;
		x[ipos] = cos(tAngle) * zeroX;
		y[ipos] = sin(tAngle) * zeroX;
	}

	return;
}