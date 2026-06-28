//
// linInterpCubic
//
//	Performs a one dimensional cubic interpolation. This methdo handles the border by repeating
//  the closest values to the point accessed (this differs from the Matlab border handling)
//	Routine is based on the <ba_inpter2> program of Brian Amberg (http://www.brian-amberg.de/)
//	
//	Modifications
//		24-sep-2014		JM		initial version

#include <stdlib.h>
#include <math.h>
#include "delayAndSum.h"

#ifdef __cplusplus
 extern "C"
#endif

// some helper functions (these are based on the 2D implementation of ba_interp2 and should be modified

//jm NOTE : function can not be static in Xcode compiler
//jm  inline static int access(int M, int y) {

inline int access(int M, int y) {
  if (y<0) y=0; else if (y>=M) y=M-1;
  return y;
}

//jm NOTE function can not be static, in Xcode compiler
//jm inline static void indices_cubic(int &f10_i,int &f11_i,int &f12_i,int &f13_i,const int y, const int &M) {

inline void indices_cubic(int &f10_i,int &f11_i,int &f12_i,int &f13_i,const int y, const int &M) {
 
	f10_i = access(M, y-1);
  f11_i = access(M, y  );
  f12_i = access(M, y+1);
  f13_i = access(M, y+2);
}

// and the routine

void interpCubic(double *pO, const double *pF, const int m, const double *pY, const int numElem ) { 
  
	const int LO = m;
  
	for (int i=0; i<numElem; ++i) {
 
    const double &y = pY[i];
    const double y_floor = floor(y);

    const double dy = y-y_floor;
    const double dyy = dy*dy;
    const double dyyy = dyy*dy;

    const double wy0 = 0.5 * (    - dy + 2.0*dyy -       dyyy);
    const double wy1 = 0.5 * (2.0      - 5.0*dyy + 3.0 * dyyy);
    const double wy2 = 0.5 * (      dy + 4.0*dyy - 3.0 * dyyy);
    const double wy3 = 0.5 * (         -     dyy +       dyyy);

		int f10_i,f11_i,f12_i,f13_i;
		indices_cubic(f10_i,f11_i,f12_i,f13_i,int(y_floor-1),m);

		pO[i] = wy0 * pF[f10_i] + wy1 * pF[f11_i] + wy2 * pF[f12_i] + wy3 * pF[f13_i];
	}
}
 
