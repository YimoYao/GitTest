//
//  TheaterViewController.m
//  ShortDramaDemo
//
//  Created by YQCMagic on 2026/6/9.
//

#import "TheaterViewController.h"

@interface TheaterViewController ()

@end


@implementation TheaterViewController

- (void)viewDidLoad {
    [super viewDidLoad];
    self.title = @"剧场中心";
    self.view.backgroundColor = [UIColor colorWithRed:0.1 green:0.1 blue:0.1 alpha:1.0];
    
    // 简易绘制两个剧集入口
    NSArray *categories = @[@"🔥 热门战神剧", @"❤️ 现代甜宠剧", @"⏳ 重生穿越剧"];
    for (int i = 0; i < categories.count; i++) {
        UIButton *btn = [UIButton buttonWithType:UIButtonTypeSystem];
        btn.frame = CGRectMake(20, 120 + i * 80, self.view.bounds.size.width - 40, 60);
        btn.backgroundColor = [UIColor darkGrayColor];
        [btn setTitle:categories[i] forState:UIControlStateNormal];
        [btn setTitleColor:[UIColor whiteColor] forState:UIControlStateNormal];
        btn.titleLabel.font = [UIFont systemFontOfSize:18];
        btn.layer.cornerRadius = 8;
        [self.view addSubview:btn];
    }
}
@end
