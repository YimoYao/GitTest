//
//  MainTabBarControllerViewController.m
//  ShortDramaDemo
//
//  Created by YQCMagic on 2026/6/9.
//

#import "MainTabBarControllerViewController.h"
#import "FeedViewController.h"
#import "TheaterViewController.h"
#import "WelfareViewController.h"
#import "MineViewController.h"

// 1. 引入系统官方的转场动画协议
@interface MainTabBarControllerViewController () <UITabBarControllerDelegate, UIViewControllerAnimatedTransitioning>

@property (nonatomic, strong) UIView *floatingTabBar;
@property (nonatomic, strong) NSMutableArray<UIButton *> *tabButtons;

@end

@implementation MainTabBarControllerViewController

- (void)viewDidLoad {
    [super viewDidLoad];
    
    self.view.backgroundColor = [UIColor blackColor];
    self.tabBar.hidden = YES;
    self.tabButtons = [NSMutableArray array];
    
    // 2. 【核心修复】：设置自身为代理，接管系统的默认硬切切换！
    self.delegate = self;
    
    [self setupChildViewControllers];
    [self setupFloatingTabBar];
    
    self.selectedIndex = 0;
}

- (void)setupChildViewControllers {
    FeedViewController *feedVC = [[FeedViewController alloc] init];
    UINavigationController *nav1 = [[UINavigationController alloc] initWithRootViewController:feedVC];
    
    TheaterViewController *theaterVC = [[TheaterViewController alloc] init];
    UINavigationController *nav2 = [[UINavigationController alloc] initWithRootViewController:theaterVC];
    
    WelfareViewController *welfareVC = [[WelfareViewController alloc] init];
    UINavigationController *nav3 = [[UINavigationController alloc] initWithRootViewController:welfareVC];
    
    MineViewController *mineVC = [[MineViewController alloc] init];
    UINavigationController *nav4 = [[UINavigationController alloc] initWithRootViewController:mineVC];
    
    self.viewControllers = @[nav1, nav2, nav3, nav4];
}

- (void)setupFloatingTabBar {
    CGFloat screenWidth = [UIScreen mainScreen].bounds.size.width;
    CGFloat screenHeight = [UIScreen mainScreen].bounds.size.height;
    
    CGFloat tabBarWidth = screenWidth - 40;
    CGFloat tabBarHeight = 64;
    
    CGFloat bottomPadding = 0;
    if (@available(iOS 11.0, *)) {
        UIWindow *window = [UIApplication sharedApplication].windows.firstObject;
        bottomPadding = window.safeAreaInsets.bottom;
    }
    if (bottomPadding == 0) bottomPadding = 15;
    
    CGFloat tabBarY = screenHeight - tabBarHeight - bottomPadding;
    
    // 1. 底层容器：只负责占位和投射阴影，背景必须是透明的
    self.floatingTabBar = [[UIView alloc] initWithFrame:CGRectMake(20, tabBarY, tabBarWidth, tabBarHeight)];
    self.floatingTabBar.backgroundColor = [UIColor clearColor]; // 【核心修改】：容器必须透明
    
    // 容器的阴影配置保持不变
    self.floatingTabBar.layer.shadowColor = [UIColor blackColor].CGColor;
    self.floatingTabBar.layer.shadowOffset = CGSizeMake(0, 4);
    self.floatingTabBar.layer.shadowOpacity = 0.2;
    self.floatingTabBar.layer.shadowRadius = 10;
    
    // 2. 【核心新增】：创建磨砂玻璃（毛玻璃）效果层
    // 因为短剧平台一般是暗色调，这里选用 UIBlurEffectStyleDark，如果是浅色UI可以用 UIBlurEffectStyleLight
    UIBlurEffect *blurEffect = [UIBlurEffect effectWithStyle:UIBlurEffectStyleDark];
    UIVisualEffectView *blurView = [[UIVisualEffectView alloc] initWithEffect:blurEffect];
    blurView.frame = self.floatingTabBar.bounds;
    blurView.layer.cornerRadius = tabBarHeight / 2.0; // 胶囊圆角
    blurView.layer.masksToBounds = YES; // 裁剪毛玻璃的边缘，使其呈现圆角
    
    // 将毛玻璃层添加到容器的最底层
    [self.floatingTabBar addSubview:blurView];
    
    // 3. 动态创建 4 个 Tab 按钮（代码基本不变）
    NSArray *titles = @[@"推荐", @"剧场", @"福利", @"我的"];
    NSArray *images = @[@"play.house.fill", @"square.grid.2x2.fill", @"gift.fill", @"person.fill"];
    
    CGFloat buttonWidth = tabBarWidth / titles.count;
    [self.tabButtons removeAllObjects];
    
    for (int i = 0; i < titles.count; i++) {
        UIButton *btn = [UIButton buttonWithType:UIButtonTypeCustom];
        btn.frame = CGRectMake(i * buttonWidth, 0, buttonWidth, tabBarHeight);
        btn.tag = i;
        
        [btn setImage:[UIImage systemImageNamed:images[i]] forState:UIControlStateNormal];
        [btn setTitle:titles[i] forState:UIControlStateNormal];
        
        [btn setTitleColor:[UIColor lightGrayColor] forState:UIControlStateNormal];
        [btn setTitleColor:[UIColor systemGreenColor] forState:UIControlStateSelected];
        btn.tintColor = [UIColor lightGrayColor];
        
        btn.titleLabel.font = [UIFont systemFontOfSize:11];
        
        CGFloat spacing = 4.0;
        CGSize imageSize = btn.imageView.frame.size;
        btn.titleEdgeInsets = UIEdgeInsetsMake(imageSize.height + spacing, -imageSize.width, 0.0, 0.0);
        CGSize titleSize = btn.titleLabel.frame.size;
        btn.imageEdgeInsets = UIEdgeInsetsMake(-titleSize.height - spacing, 0.0, 0.0, -titleSize.width);
        
        [btn addTarget:self action:@selector(tabButtonItemClicked:) forControlEvents:UIControlEventTouchUpInside];
        
        // ⚠️ 把按钮直接加到容器上（它们会自然地盖在毛玻璃层 blurView 之上）
        [self.floatingTabBar addSubview:btn];
        [self.tabButtons addObject:btn];
        
        if (i == 0) {
            btn.selected = YES;
            btn.tintColor = [UIColor systemGreenColor];
        }
    }
    
    [self.view addSubview:self.floatingTabBar];
}

#pragma mark - 悬浮按钮点击事件
- (void)tabButtonItemClicked:(UIButton *)sender {
    if (sender.tag < 0 || sender.tag >= self.viewControllers.count) return;
    if (self.selectedIndex == sender.tag) return;
    
    // 1. 更新按钮高亮与 Q 弹动效
    for (UIButton *btn in self.tabButtons) {
        btn.selected = (btn.tag == sender.tag);
        btn.tintColor = btn.selected ? [UIColor systemGreenColor] : [UIColor lightGrayColor];
    }
    
    [UIView animateWithDuration:0.1 animations:^{
        sender.transform = CGAffineTransformMakeScale(0.85, 0.85);
    } completion:^(BOOL finished) {
        [UIView animateWithDuration:0.25 delay:0 usingSpringWithDamping:0.4 initialSpringVelocity:10 options:0 animations:^{
            sender.transform = CGAffineTransformIdentity;
        } completion:nil];
    }];
    
    // 2. 【核心化简】：直接触发系统的切换。系统检测到 delegate 后，会自动去调用下面的动画代码！
    self.selectedIndex = sender.tag;
}

#pragma mark - UITabBarControllerDelegate
// 告诉系统：我要用我自己写的动画类（返回 self）来接管这次页面切换
- (id<UIViewControllerAnimatedTransitioning>)tabBarController:(UITabBarController *)tabBarController animationControllerForTransitionFromViewController:(UIViewController *)fromVC toViewController:(UIViewController *)toVC {
    return self;
}

#pragma mark - UIViewControllerAnimatedTransitioning
// 定义动画时长
- (NSTimeInterval)transitionDuration:(id<UIViewControllerContextTransitioning>)transitionContext {
    return 0.60;
}

// 在这里实现你的物理弹性动画
- (void)animateTransition:(id<UIViewControllerContextTransitioning>)transitionContext {
    // 1. 获取系统提供的安全沙盒环境 (ContainerView) 和新旧控制器
    UIView *containerView = [transitionContext containerView];
    UIViewController *fromVC = [transitionContext viewControllerForKey:UITransitionContextFromViewControllerKey];
    UIViewController *toVC = [transitionContext viewControllerForKey:UITransitionContextToViewControllerKey];
    
    UIView *fromView = fromVC.view;
    UIView *toView = toVC.view;
    
    // 2. 计算方向
    NSInteger fromIndex = [self.viewControllers indexOfObject:fromVC];
    NSInteger toIndex = [self.viewControllers indexOfObject:toVC];
    BOOL isScrollingRight = toIndex > fromIndex;
    
    CGFloat screenWidth = containerView.bounds.size.width;
    CGFloat screenHeight = containerView.bounds.size.height;
    
    CGFloat startX = isScrollingRight ? screenWidth : -screenWidth;
    CGFloat offsetFromViewX = isScrollingRight ? -screenWidth * 0.3 : screenWidth * 0.3;
    
    // 3. 将新页面放入系统提供的沙盒中，并设置起始位置
    toView.frame = CGRectMake(startX, 0, screenWidth, screenHeight);
    [containerView addSubview:toView];
    
    // 4. 执行物理弹性动画
    [UIView animateWithDuration:[self transitionDuration:transitionContext]
                          delay:0
         usingSpringWithDamping:0.85
          initialSpringVelocity:1.2
                        options:UIViewAnimationOptionCurveEaseInOut
                     animations:^{
        
        toView.frame = containerView.bounds;
        fromView.frame = CGRectMake(offsetFromViewX, 0, screenWidth, screenHeight);
        fromView.alpha = 0.5;
        
    } completion:^(BOOL finished) {
        
        // 恢复旧页面的状态
        fromView.frame = containerView.bounds;
        fromView.alpha = 1.0;
        
        // 5. 通知系统动画彻底结束，系统会在底层完美无缝地接管最终的图层状态
        BOOL wasCancelled = [transitionContext transitionWasCancelled];
        [transitionContext completeTransition:!wasCancelled];
    }];
}

@end
