//
//  DramaCellCollectionViewCell.m
//  ShortDramaDemo
//

#import "DramaCellCollectionViewCell.h"

@interface DramaCellCollectionViewCell()
@property (nonatomic, strong) AVPlayer *player;
@property (nonatomic, strong) UILabel *titleLabel;
@property (nonatomic, strong) UIButton *likeButton;
@property (nonatomic, strong) UIView *lockMaskView;
@property (nonatomic, assign) BOOL isLiked;
@property (nonatomic, strong) NSString *videoUrlString;

// 【终极修复】使用 UIImageView 代替 UIButton 展示中间的暂停图标，100% 能渲染出来
@property (nonatomic, strong) UIImageView *centerPlayIcon;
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
    self.titleLabel = [[UILabel alloc] init];
    self.titleLabel.textColor = [UIColor whiteColor];
    self.titleLabel.numberOfLines = 0;
    self.titleLabel.font = [UIFont boldSystemFontOfSize:18];
    [self.contentView addSubview:self.titleLabel];
    
    // 2. 右侧点赞按钮
    self.likeButton = [UIButton buttonWithType:UIButtonTypeCustom];
    [self.likeButton setImage:[UIImage systemImageNamed:@"heart"] forState:UIControlStateNormal];
    [self.likeButton setImage:[UIImage systemImageNamed:@"heart.fill"] forState:UIControlStateSelected];
    self.likeButton.tintColor = [UIColor whiteColor];
    [self.likeButton addTarget:self action:@selector(likeBtnClicked:) forControlEvents:UIControlEventTouchUpInside];
    [self.contentView addSubview:self.likeButton];
    
    // 3. 付费解锁遮罩层
    self.lockMaskView = [[UIView alloc] init];
    self.lockMaskView.backgroundColor = [UIColor colorWithWhite:0 alpha:0.85];
    self.lockMaskView.hidden = YES;
    
    UILabel *lockTip = [[UILabel alloc] initWithFrame:CGRectMake(0, [UIScreen mainScreen].bounds.size.height/2 - 50, [UIScreen mainScreen].bounds.size.width, 30)];
    lockTip.text = @"本集为付费剧集，请解锁后观看";
    lockTip.textColor = [UIColor whiteColor];
    lockTip.textAlignment = NSTextAlignmentCenter;
    [self.lockMaskView addSubview:lockTip];
    
    UIButton *unlockBtn = [UIButton buttonWithType:UIButtonTypeSystem];
    unlockBtn.frame = CGRectMake([UIScreen mainScreen].bounds.size.width/2 - 75, [UIScreen mainScreen].bounds.size.height/2, 150, 44);
    [unlockBtn setTitle:@"看广告免费解锁" forState:UIControlStateNormal];
    unlockBtn.backgroundColor = [UIColor systemGreenColor];
    [unlockBtn setTitleColor:[UIColor whiteColor] forState:UIControlStateNormal];
    unlockBtn.layer.cornerRadius = 22;
    [unlockBtn addTarget:self action:@selector(unlockBtnClicked) forControlEvents:UIControlEventTouchUpInside];
    [self.lockMaskView addSubview:unlockBtn];
    [self.contentView addSubview:self.lockMaskView];
    
    // 4. 【核心修复】：屏幕正中央的暂停/播放状态图标
    self.centerPlayIcon = [[UIImageView alloc] init];
    if (@available(iOS 13.0, *)) {
        // 配置超大、略微加粗的符号，质感更好
        UIImageConfiguration *config = [UIImageSymbolConfiguration configurationWithPointSize:64 weight:UIImageSymbolWeightRegular];
        self.centerPlayIcon.image = [UIImage systemImageNamed:@"play.fill" withConfiguration:config];
    }
    self.centerPlayIcon.tintColor = [UIColor colorWithWhite:1.0 alpha:0.85]; // 85% 半透明白
    self.centerPlayIcon.alpha = 0.0; // 默认视频播放时是隐藏的
    
    // 给图标加一层黑色阴影。防止在一些白色的视频画面中看不清白色的图标
    self.centerPlayIcon.layer.shadowColor = [UIColor blackColor].CGColor;
    self.centerPlayIcon.layer.shadowOffset = CGSizeMake(0, 3);
    self.centerPlayIcon.layer.shadowOpacity = 0.4;
    self.centerPlayIcon.layer.shadowRadius = 5;
    
    [self.contentView addSubview:self.centerPlayIcon];
}

// 布局所有子控件 (当 bounds 发生改变时被调用)
- (void)layoutSubviews {
    [super layoutSubviews];
    
    CGFloat screenWidth = self.bounds.size.width;
    CGFloat screenHeight = self.bounds.size.height;
    
    self.playerLayer.frame = self.bounds;
    self.lockMaskView.frame = self.bounds;
    self.titleLabel.frame = CGRectMake(20, screenHeight - 160, screenWidth - 100, 60);
    self.likeButton.frame = CGRectMake(screenWidth - 70, screenHeight - 220, 50, 50);
    
    // 让播放图标绝对居中
    CGFloat iconSize = 90.0;
    self.centerPlayIcon.frame = CGRectMake((screenWidth - iconSize) / 2.0,
                                           (screenHeight - iconSize) / 2.0,
                                           iconSize, iconSize);
}

- (void)configureWithTitle:(NSString *)title isLocked:(BOOL)isLocked videoURL:(NSString *)urlStr {
    self.titleLabel.text = title;
    self.lockMaskView.hidden = !isLocked;
    self.videoUrlString = urlStr;
    
    if (!isLocked && urlStr) {
        // 防重复添加
        if (self.playerLayer) {
            [self.playerLayer removeFromSuperlayer];
        }
        
        NSURL *url = [NSURL URLWithString:urlStr];
        self.player = [AVPlayer playerWithURL:url];
        self.playerLayer = [AVPlayerLayer playerLayerWithPlayer:self.player];
        self.playerLayer.frame = self.bounds;
        self.playerLayer.videoGravity = AVLayerVideoGravityResizeAspectFill;
        
        // 确保视频层被塞在最底下，绝不遮挡 UI！
        [self.contentView.layer insertSublayer:self.playerLayer atIndex:0];
    }
}

#pragma mark - 核心交互逻辑：播放、暂停与动画

- (void)play {
    if (self.player && self.player.rate == 0) {
        [self.player play];
        
        // 【播放时】：图标放大并渐隐消失
        [UIView animateWithDuration:0.2 animations:^{
            self.centerPlayIcon.alpha = 0.0;
            self.centerPlayIcon.transform = CGAffineTransformMakeScale(1.5, 1.5);
        } completion:^(BOOL finished) {
            self.centerPlayIcon.transform = CGAffineTransformIdentity;
        }];
    }
}

- (void)pause {
    if (self.player && self.player.rate != 0) {
        [self.player pause];
        
        // 【终极防御】：强行把图标拉到所有视图的最顶层，神仙来了也挡不住它
        [self.contentView bringSubviewToFront:self.centerPlayIcon];
        
        // 【暂停时】：图标从内部弹簧般 Q 弹显现
        self.centerPlayIcon.transform = CGAffineTransformMakeScale(0.4, 0.4);
        [UIView animateWithDuration:0.35 delay:0 usingSpringWithDamping:0.6 initialSpringVelocity:5 options:UIViewAnimationOptionCurveEaseInOut animations:^{
            self.centerPlayIcon.alpha = 1.0;
            self.centerPlayIcon.transform = CGAffineTransformIdentity;
        } completion:nil];
    }
}

- (void)togglePlayPause {
    if (self.player) {
        // rate == 0 代表当前处于静止（暂停）状态
        if (self.player.rate == 0) {
            [self play];
        } else {
            [self pause];
        }
    }
}

#pragma mark - 按钮事件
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
    self.centerPlayIcon.alpha = 0.0;
}

@end
