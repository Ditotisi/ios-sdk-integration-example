#import <Foundation/Foundation.h>
#import <UIKit/UIKit.h>

@interface VerihubsCoreC : NSObject
    
- (void) initialization;
- (void) deinitialization;
- (int*) detectFace: (UIImage *) image index:(int) index;
- (float*) getLandmarks;
- (float*) getSpoof: (int) index;
- (int) detectAttribute;
- (double) detectBlurSelfie;
- (double) detectDarkSelfie;
- (int) detectGraySelfie;
- (UIImage *) analysis: (int) index;
- (UIImage *) getImage: (int) index;
    
@end
