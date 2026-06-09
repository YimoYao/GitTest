---
name: ShortDramaDemo
last_updated: 2026-06-09
---

# ShortDramaDemo Strategy

## Target problem

上班族在通勤或睡前只有 10–20 分钟，想快速找到能看下去的短剧；但网络与内存压力导致连续刷下去容易出现卡顿、黑屏，体验下降。

## Our approach

优先保证流畅播放；为此不做复杂社交。

## Who it's for

**Primary:** 通勤族 — 雇佣 ShortDramaDemo 来消磨路上的碎片时间。

## Key metrics

- **视频加载时间** — 每条刷出的视频从出现到首帧画面的耗时；客户端埋点
- **页面切换首帧渲染时间** — Tab/页面切换后到首帧渲染完成的耗时；客户端埋点
- **广告插入密度** — 连续刷 10 部不同剧时插入的广告次数；客户端 + 广告 SDK

## Tracks

### 播放性能

预加载、内存回收、弱网降级，保证通勤用户连续刷时不卡顿、不黑屏。

_Why it serves the approach:_ 流畅播放是核心承诺，这是最直接的投资面。

### 交互反馈

Tab 切换、页面跳转等交互的响应速度与动效质量。

_Why it serves the approach:_ 碎片时间场景下，任何交互迟滞都会放大「不值得继续刷」的感受。

### 推荐算法

Feed 按「剧」混排，帮助用户快速发现感兴趣、愿意追下去的短剧。

_Why it serves the approach:_ 通勤用户需要在有限时间内秒级找到能看下去的内容，发现效率是流畅体验的前提。

### 广告插入

控制广告频次与时机，在变现与连续观看体验之间取得平衡。

_Why it serves the approach:_ 变现不能牺牲流畅播放，需独立优化插入策略。

## Not working on

- 复杂社交（评论社区、好友互动、UGC 分享链路等）
