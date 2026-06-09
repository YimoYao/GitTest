//
//  WelfareViewController.m
//  ShortDramaDemo
//
//  Created by YQCMagic on 2026/6/9.
//

#import "WelfareViewController.h"

@interface WelfareViewController ()

@end


@implementation WelfareViewController

- (void)viewDidLoad {
    [super viewDidLoad];
    self.title = @"福利中心";
    self.view.backgroundColor = [UIColor colorWithRed:0.15 green:0.15 blue:0.15 alpha:1.0];
    
    UILabel *coinLabel = [[UILabel alloc] initWithFrame:CGRectMake(20, 130, 200, 40)];
    coinLabel.text = @"我的金币: 🪙 150";
    coinLabel.textColor = [UIColor systemOrangeColor];
    coinLabel.font = [UIFont boldSystemFontOfSize:24];
    [self.view addSubview:coinLabel];
    
    UIButton *taskBtn = [UIButton buttonWithType:UIButtonTypeCustom];
    taskBtn.frame = CGRectMake(20, 200, self.view.bounds.size.width - 40, 50);
    taskBtn.backgroundColor = [UIColor systemOrangeColor];
    [taskBtn setTitle:@"每日签到 (+50金币)" forState:UIControlStateNormal];
    [taskBtn setTitleColor:[UIColor whiteColor] forState:UIControlStateNormal];
    taskBtn.layer.cornerRadius = 10;
    [taskBtn addTarget:self action:@selector(signInSuccess) forControlEvents:UIControlEventTouchUpInside];
    [self.view addSubview:taskBtn];
}

- (void)signInSuccess {
    UIAlertController *alert = [UIAlertController alertControllerWithTitle:@"签到成功" message:@"获得 🪙50 金币！" preferredStyle:UIAlertControllerStyleAlert];
    [alert addAction:[UIAlertAction actionWithTitle:@"确定" style:UIAlertActionStyleDefault handler:nil]];
    [self presentViewController:alert animated:YES completion:nil];
}
@end
