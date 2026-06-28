//
// GetScalarParameters
//
//		this function getrs the scalar parameters for the DelayAnd Sum and stores these
//    in a structure
//
//		Modifications
//			22-sep-2014		JM	  initial version

#include "delayAndSum.h"

// default values  THIS CAN BE SET IN GENERAL HEADER FILE

#define TANGLE					0
#define PITCH						135e-6F
#define FS							39e6F
#define C								1540
#define RANGLE					0
#define FNUMBER					0.875F
#define APODFUNCTION		3
#define APODPERCENT			70
#define FIRSTRECVELEM		1
#define SYMAPERTURE     0
#define TDCANGLE        0 

#ifdef __cplusplus
extern "C"
#endif

void getScalarParameters(parmStruct *parm,int nrElements,int nrhs,const mxArray *prhs[]) {
	
	parm->tAngle = (double)((nrhs>=1?mxGetScalar(prhs[2]):TANGLE) * 2.0 * PI/360.0);
	parm->pitch = (nrhs>=2?(double)mxGetScalar(prhs[3]):PITCH);
	parm->fs = (nrhs>3?(double)mxGetScalar(prhs[4]):FS);
	parm->c = (nrhs>4?(double)mxGetScalar(prhs[5]):C);
	parm->rAngle = (double)((nrhs>=7?mxGetScalar(prhs[8]):RANGLE) * 2 * PI/360.0);
	parm->fNumber = (nrhs>8?(double)mxGetScalar(prhs[9]):FNUMBER);
	parm->apodFunction = (nrhs>9?(int)mxGetScalar(prhs[10]):APODFUNCTION);
	parm->apodPercent = (nrhs>10?(double)mxGetScalar(prhs[11]):APODPERCENT);
	parm->firstRecvElement = (nrhs>12?(int)mxGetScalar(prhs[13]):FIRSTRECVELEM);
	parm->lastRecvElement = (nrhs>13?(int)mxGetScalar(prhs[14]):nrElements);
	parm->symAperture = (nrhs>14?(int)mxGetScalar(prhs[15]):SYMAPERTURE);

	return;
}
