//
// delayAndSum
//
//    this function is the interface for the <delayAndSum>. It performs the delay-and-sum
//    reconstruction to generate beam-formed RF daa out of single-element RF data
//	  If ALL the data is on the GPU, the GPU is used for the calculation, else a multi-threaded
//    approach on CPU is used
//
//		Input arguments
//			- elemData					: matrix containin the received RF-signal for each transducer element, 1st dimension
//													: sample point, 2nd dimension elements
//			- tAngle						: beam steering angle used in transmit during actual acquisition (in deg)
//			- pitch							: element pitch of the transducer [m]
//			- fs								: sampling frequency of transducer [Hz]
//			- c									: speed of sound [m/s]
//			- x									: x-coordinates of points to perform the beamforming for
//			- y									: y-coordinates of points to perform the beamforming for
//			- rAngle						: desired beam steering angle in receive [deg]
//			- fNumber						: fNumber for dynamic apodization in receive
//			- apodFunction      : apodization function to use : 1=rectwin, 2=hanning, 3=hamming
//			- apodPercent				: percentage of full apodFunction windhwo shpe to use for apodization
//			- delayCorrection		: additional offset in transmit for each individual element that needs
//													: to be corrected for
//			- firstRecvElement	: the number of the first active element in receive counted with respect
//													: to the leftside of the transducer, acts as the left border of the active
//													: transducer. This is to avoud asymmetric contribution of elements
//			- lastRecvEleement	: the number of the last active element in receive counted with respect to
//													: the leftside of the transducer, acts as the right border of the active 
//							   					: transducer. This is to avoid asymetric contribution of element
//			- symAperture       : set to 1 if aperture mut be symetric if border of transducer is crossed
//                          : when selecting contributing elements for beamforming a point (x,y). 0 if
//													: aperture is aymetric 
//		Output arguments
//			- rfData						: beam-formed rfData at desired points
//			- outOfRange				: vector of 0 and 1. ! if the image point coolud not be properly reconstructed
//													: because RF data for a certain element was asked for a timepoint outside the
//													: acquisition time
//
//	Modifications
//		27-aug-2014		JM   initial version
//	    08-okt-2014		JM   only CPU supported

#include "mex.h"
#include "delayAndSum.h"

void mexFunction(int nlhs, mxArray *plhs[], int nrhs, const mxArray *prhs[]) {

	// if no arguments are given, the build version date is given

	if ((nrhs == 0) && (nlhs == 0)) mexPrintf(">>> %s (version dated : %s)\n\n",__FILE__,__DATE__);
	if ((nrhs < 1) || (nrhs > 16)) { 
		mexErrMsgTxt("\n [rfData,outOfRange] = delayAndSum(elemData,tAngle,pitch,fs,c,x,y,rAngle,apodFunction, apodPercent \n                                   delayCorrection,firstRecvElement,lastRecvElement,symAperture");
	}
		
	// and do the job

	bool jobDone = parmHandlingOnCPU(nlhs,plhs,nrhs,prhs);
	if (!jobDone) {
		mexErrMsgTxt("\n [rfData,outOfRange] = delayAndSum(elemData,tAngle,pitch,fs,c,x,y,rAngle,apodFunction, apodPercent \n                                   delayCorrection,firstRecvElement,lastRecvElement,symAperture");
	}

}
