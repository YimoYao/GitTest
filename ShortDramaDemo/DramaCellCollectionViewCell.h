//
//  DramaCellCollectionViewCell.h
//  ShortDramaDemo
//
//  Created by YQCMagic on 2026/6/9.
//

#import <UIKit/UIKit.h>
#import <AVFoundation/AVFoundation.h>

NS_ASSUME_NONNULL_BEGIN

@interface DramaCellCollectionViewCell : UICollectionViewCell
@property (nonatomic, strong) AVPlayerLayer *playerLayer;
@property (nonatomic, copy) void (^likeBlock)(BOOL isLiked);
@property (nonatomic, copy) void (^unlockBlock)(void);

- (void)configureWithTitle:(NSString *)title isLocked:(BOOL)isLocked videoURL:(NSString *)urlStr;
- (void)play;
- (void)pause;
@end

NS_ASSUME_NONNULL_END
