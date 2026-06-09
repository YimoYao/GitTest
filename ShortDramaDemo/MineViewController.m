//
//  MineViewController.m
//  ShortDramaDemo
//
//  Created by YQCMagic on 2026/6/9.
//

#import "MineViewController.h"

@interface MineViewController ()

@end

@implementation MineViewController

- (void)viewDidLoad {
    [super viewDidLoad];
    self.title = @"个人中心";
    self.view.backgroundColor = [UIColor colorWithRed:0.1 green:0.1 blue:0.1 alpha:1.0];
    
    // 头像模拟
    UIView *avatarView = [[UIView alloc] initWithFrame:CGRectMake(20, 120, 80, 80)];
    avatarView.backgroundColor = [UIColor lightGrayColor];
    avatarView.layer.cornerRadius = 40;
    [self.view addSubview:avatarView];
    
    UILabel *nameLabel = [[UILabel alloc] initWithFrame:CGRectMake(120, 140, 200, 30)];
    nameLabel.text = @"短剧追剧达人_007";
    nameLabel.textColor = [UIColor whiteColor];
    nameLabel.font = [UIFont boldSystemFontOfSize:18];
    [self.view addSubview:nameLabel];
    
    // 追剧历史栏
    UILabel *historyTitle = [[UILabel alloc] initWithFrame:CGRectMake(20, 240, 200, 30)];
    historyTitle.text = @"最近观看历史";
    historyTitle.textColor = [UIColor lightGrayColor];
    [self.view addSubview:historyTitle];
    
    UIView *historyItem = [[UIView alloc] initWithFrame:CGRectMake(20, 280, self.view.bounds.size.width - 40, 60)];
    historyItem.backgroundColor = [UIColor darkGrayColor];
    historyItem.layer.cornerRadius = 8;
    [self.view addSubview:historyItem];
    
    UILabel *historyLabel = [[UILabel alloc] initWithFrame:CGRectMake(15, 15, 300, 30)];
    historyLabel.text = @"《霸总爱上保洁阿姨》 看到第2集";
    historyLabel.textColor = [UIColor whiteColor];
    [historyItem addSubview:historyLabel];
}
@end
