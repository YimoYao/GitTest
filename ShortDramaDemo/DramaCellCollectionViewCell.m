//
//  DramaCellCollectionViewCell.m
//  ShortDramaDemo
//
//  Created by YQCMagic on 2026/6/9.
//

#import "DramaCellCollectionViewCell.h"

@interface DramaCellCollectionViewCell()
@property (nonatomic, strong) AVPlayer *player;
@property (nonatomic, strong) UILabel *titleLabel;
@property (nonatomic, strong) UIButton *likeButton;
@property (nonatomic, strong) UIView *lockMaskView; // 锁屏遮罩
@property (nonatomic, assign) BOOL isLiked;
@property (nonatomic, strong) NSString *videoUrlString;
@end

@implementation DramaCellCollectionViewCell
- (instancetype)initWithFrame:(CGRect)frame {
    self = [super initWithFrame:frame];
    if (self) {
        self.backgroundColor = [UIColor blackColor];
        [self setupUI];
    }
    return self;
}

- (void)setupUI {
    // 1. 标题
    self.titleLabel = [[UILabel alloc] initWithFrame:CGRectMake(20, self.bounds.size.height - 150, 250, 60)];
    self.titleLabel.textColor = [UIColor whiteColor];
    self.titleLabel.numberOfLines = 0;
    self.titleLabel.font = [UIFont boldSystemFontOfSize:18];
    [self.contentView addSubview:self.titleLabel];
    
    // 2. 右侧点赞按钮
    self.likeButton = [UIButton buttonWithType:UIButtonTypeCustom];
    self.likeButton.frame = CGRectMake(self.bounds.size.width - 70, self.bounds.size.height - 200, 50, 50);
    [self.likeButton setImage:[UIImage systemImageNamed:@"heart"] forState:UIControlStateNormal];
    [self.likeButton setImage:[UIImage systemImageNamed:@"heart.fill"] forState:UIControlStateSelected];
    self.likeButton.tintColor = [UIColor whiteColor];
    [self.likeButton addTarget:self action:@selector(likeBtnClicked:) forControlEvents:UIControlEventTouchUpInside];
    [self.contentView addSubview:self.likeButton];
    
    // 3. 付费解锁遮罩层
    self.lockMaskView = [[UIView alloc] initWithFrame:self.bounds];
    self.lockMaskView.backgroundColor = [UIColor colorWithWhite:0 alpha:0.85];
    self.lockMaskView.hidden = YES;
    
    UILabel *lockTip = [[UILabel alloc] initWithFrame:CGRectMake(0, self.bounds.size.height/2 - 50, self.bounds.size.width, 30)];
    lockTip.text = @"本集为付费剧集，请解锁后观看";
    lockTip.textColor = [UIColor whiteColor];
    lockTip.textAlignment = NSTextAlignmentCenter;
    [self.lockMaskView addSubview:lockTip];
    
    UIButton *unlockBtn = [UIButton buttonWithType:UIButtonTypeSystem];
    unlockBtn.frame = CGRectMake(self.bounds.size.width/2 - 75, self.bounds.size.height/2, 150, 44);
    [unlockBtn setTitle:@"看广告免费解锁" forState:UIControlStateNormal];
    unlockBtn.backgroundColor = [UIColor systemGreenColor];
    [unlockBtn setTitleColor:[UIColor whiteColor] forState:UIControlStateNormal];
    unlockBtn.layer.cornerRadius = 22;
    [unlockBtn addTarget:self action:@selector(unlockBtnClicked) forControlEvents:UIControlEventTouchUpInside];
    [self.lockMaskView addSubview:unlockBtn];
    
    [self.contentView addSubview:self.lockMaskView];
    // 底部留出大约 100 像素给悬浮 TabBar 和安全区
    CGFloat screenWidth = [UIScreen mainScreen].bounds.size.width;
    CGFloat screenHeight = [UIScreen mainScreen].bounds.size.height;

    self.titleLabel.frame = CGRectMake(20, screenHeight - 160, screenWidth - 100, 60);
    self.likeButton.frame = CGRectMake(screenWidth - 70, screenHeight - 220, 50, 50);
}

- (void)configureWithTitle:(NSString *)title isLocked:(BOOL)isLocked videoURL:(NSString *)urlStr {
    self.titleLabel.text = title;
    self.lockMaskView.hidden = !isLocked;
    self.videoUrlString = urlStr;
    
    // 顺便把锁屏遮罩也全屏化
    self.lockMaskView.frame = [UIScreen mainScreen].bounds;
    
    if (!isLocked && urlStr) {
        NSURL *url = [NSURL URLWithString:urlStr];
        self.player = [AVPlayer playerWithURL:url];
        self.playerLayer = [AVPlayerLayer playerLayerWithPlayer:self.player];
        
        // 核心修改 1：确保播放图层完全覆盖全屏
        self.playerLayer.frame = [UIScreen mainScreen].bounds;
        
        // 核心修改 2：使用 AspectFill 模式。如果视频比例不对，它会自动裁剪并无缝铺满全屏，不会留黑边
        self.playerLayer.videoGravity = AVLayerVideoGravityResizeAspectFill;
        
        [self.contentView.layer insertSublayer:self.playerLayer atIndex:0];
    }
}

- (void)play {
    if (self.player) [self.player play];
}

- (void)pause {
    if (self.player) [self.player pause];
}

- (void)likeBtnClicked:(UIButton *)sender {
    sender.selected = !sender.selected;
    sender.tintColor = sender.selected ? [UIColor systemRedColor] : [UIColor whiteColor];
    if (self.likeBlock) self.likeBlock(sender.selected);
}

- (void)unlockBtnClicked {
    if (self.unlockBlock) self.unlockBlock();
}

- (void)prepareForReuse {
    [super prepareForReuse];
    [self.playerLayer removeFromSuperlayer];
    self.player = nil;
    self.likeButton.selected = NO;
    self.likeButton.tintColor = [UIColor whiteColor];
    self.lockMaskView.hidden = YES;
}

@end
