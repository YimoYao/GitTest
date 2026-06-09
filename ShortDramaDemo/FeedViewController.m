//
//  FeedViewController.m
//  ShortDramaDemo
//
//  Created by YQCMagic on 2026/6/9.
//

#import "FeedViewController.h"
#import "DramaCellCollectionViewCell.h"

@interface FeedViewController ()<UICollectionViewDelegate, UICollectionViewDataSource>
@property (nonatomic, strong) UICollectionView *collectionView;
@property (nonatomic, strong) NSMutableArray *dataSource;
@end

@implementation FeedViewController

- (void)viewDidLoad {
    [super viewDidLoad];
    self.navigationController.navigationBarHidden = YES;
    self.view.backgroundColor = [UIColor blackColor];
    
    
    self.dataSource = [@[
        @{@"title":@"《霸总爱上保洁阿姨》第1集", @"locked":@NO, @"url":@"https://www.w3schools.com/html/movie.mp4"},
        @{@"title":@"《霸总爱上保洁阿姨》第2集", @"locked":@NO, @"url":@"https://www.w3schools.com/html/movie.mp4"},
        @{@"title":@"《霸总爱上保洁阿姨》第3集", @"locked":@YES, @"url":@"https://www.w3schools.com/html/movie.mp4"}
    ] mutableCopy];
    
    [self setupCollectionView];
    UITapGestureRecognizer *tapGesture = [[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(handleScreenTap:)];
    [self.collectionView addGestureRecognizer:tapGesture];
}

- (void)setupCollectionView {
    UICollectionViewFlowLayout *layout = [[UICollectionViewFlowLayout alloc] init];
    layout.scrollDirection = UICollectionViewScrollDirectionVertical;
    
    // 确保 Cell 尺寸和屏幕完全一致
    layout.itemSize = [UIScreen mainScreen].bounds.size;
    layout.minimumLineSpacing = 0;
    layout.minimumInteritemSpacing = 0;
    
    // 核心修改：CollectionView 的 Frame 必须是完整的屏幕宽高
    self.collectionView = [[UICollectionView alloc] initWithFrame:[UIScreen mainScreen].bounds collectionViewLayout:layout];
    self.collectionView.pagingEnabled = YES;
    self.collectionView.backgroundColor = [UIColor blackColor];
    self.collectionView.delegate = self;
    self.collectionView.dataSource = self;
    
    // 关键属性：阻止系统因为刘海屏/状态栏自动向下推移视图
    if (@available(iOS 11.0, *)) {
        self.collectionView.contentInsetAdjustmentBehavior = UIScrollViewContentInsetAdjustmentNever;
    } else {
        self.automaticallyAdjustsScrollViewInsets = NO;
    }
    
    [self.collectionView registerClass:[DramaCellCollectionViewCell class] forCellWithReuseIdentifier:@"DramaCell"];
    [self.view addSubview:self.collectionView];
}

#pragma mark - UICollectionView DataSource & Delegate

- (NSInteger)collectionView:(UICollectionView *)collectionView numberOfItemsInSection:(NSInteger)section {
    return self.dataSource.count;
}

- (UICollectionViewCell *)collectionView:(UICollectionView *)collectionView cellForItemAtIndexPath:(NSIndexPath *)indexPath {
    DramaCellCollectionViewCell *cell = [collectionView dequeueReusableCellWithReuseIdentifier:@"DramaCell" forIndexPath:indexPath];
    NSDictionary *data = self.dataSource[indexPath.item];
    
    __weak typeof(self) weakSelf = self;
    [cell configureWithTitle:data[@"title"] isLocked:[data[@"locked"] boolValue] videoURL:data[@"url"]];
    
    // 互动1：点赞回调
    cell.likeBlock = ^(BOOL isLiked) {
        NSLog(@"用户对第 %ld 集点击了点赞：%d", (long)indexPath.item + 1, isLiked);
    };
    
    // 互动2：解锁回调
    cell.unlockBlock = ^{
        [weakSelf fakeUnlockActionAtIndexPath:indexPath];
    };
    
    return cell;
}

// 模拟看广告解锁逻辑
- (void)fakeUnlockActionAtIndexPath:(NSIndexPath *)indexPath {
    UIAlertController *alert = [UIAlertController alertControllerWithTitle:@"正在播放广告..." message:@"广告剩余 3 秒" preferredStyle:UIAlertControllerStyleAlert];
    [self presentViewController:alert animated:YES completion:nil];
    
    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(3.0 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
        [alert dismissViewControllerAnimated:YES completion:^{
            // 修改数据源状态为已解锁
            NSMutableDictionary *mutableData = [self.dataSource[indexPath.item] mutableCopy];
            mutableData[@"locked"] = @NO;
            self.dataSource[indexPath.item] = mutableData;
            
            // 刷新当前行
            [self.collectionView reloadItemsAtIndexPaths:@[indexPath]];
            
            // 延迟一点点自动播放
            dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(0.1 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
                DramaCellCollectionViewCell *cell = (DramaCellCollectionViewCell *)[self.collectionView cellForItemAtIndexPath:indexPath];
                [cell play];
            });
        }];
    });
}

- (void)scrollViewDidEndDecelerating:(UIScrollView *)scrollView {
    // 【核心修复】因为现在的短剧 cell 是铺满全屏的，所以直接用 view 完整高度计算，防止定位偏移
    CGFloat cellHeight = self.view.bounds.size.height;
    NSInteger index = (scrollView.contentOffset.y + cellHeight / 2) / cellHeight;
    
    // 停掉所有可见 cell 的播放
    for (DramaCellCollectionViewCell *cell in self.collectionView.visibleCells) {
        [cell pause];
    }
    
    // 播放当前居中的 cell
    if (index >= 0 && index < self.dataSource.count) {
        DramaCellCollectionViewCell *currentCell = (DramaCellCollectionViewCell *)[self.collectionView cellForItemAtIndexPath:[NSIndexPath indexPathForItem:index inSection:0]];
        [currentCell play];
    }
}

// ⚠️ 新增：处理点击事件
- (void)handleScreenTap:(UITapGestureRecognizer *)gesture {
    // 1. 获取当前屏幕正在展示的那个 Cell 索引
    CGFloat cellHeight = self.view.bounds.size.height;
    NSInteger currentIndex = (self.collectionView.contentOffset.y + cellHeight / 2) / cellHeight;
    
    if (currentIndex >= 0 && currentIndex < self.dataSource.count) {
        // 2. 取出当前正在播放的 Cell
        NSIndexPath *indexPath = [NSIndexPath indexPathForItem:currentIndex inSection:0];
        DramaCellCollectionViewCell *currentCell = (DramaCellCollectionViewCell *)[self.collectionView cellForItemAtIndexPath:indexPath];
        
        // 3. 让他反转状态
        if (currentCell) {
            [currentCell togglePlayPause];
        }
    }
}
@end
