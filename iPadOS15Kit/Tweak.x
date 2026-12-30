#import <UIKit/UIKit.h>
#import <QuartzCore/QuartzCore.h>
#import <math.h>

// ===== ГЛАВНЫЕ НАСТРОЙКИ iPadOS15Kit =====
// Док и полоса жестов
static const CGFloat kDockBottomLift   = 26.0;   // Подъём дока вверх
static const CGFloat kDockSideInset    = 22.0;   // Отступ дока слева и справа
static const CGFloat kDockCorner       = 26.0;   // Скругление дока
static const CGFloat kBarWidth         = 220.0;  // Ширина белой полосы
static const CGFloat kBarHeight        = 5.0;    // Толщина белой полосы
static const CGFloat kBarBottomGap     = 6.0;    // Отступ полосы снизу

// Папки и многозадачность
static const CGFloat kFolderOpenCorner = 30.0;   // Скругление открытой папки
static const CGFloat kFolderIconCorner = 18.0;   // Скругление иконки папки
static const CGFloat kCardCorner       = 22.0;   // Скругление карточек в App Switcher

// Пункт управления (правый верхний угол)
static const CGFloat kCCWidth          = 360.0;  // Ширина карточки CC
static const CGFloat kCCMaxHeight      = 420.0;  // Максимальная высота карточки CC
static const CGFloat kCCCorner         = 26.0;   // Скругление CC
static const CGFloat kCCMarginRight    = 16.0;   // Отступ справа
static const CGFloat kCCMarginTop      = 28.0;   // Отступ сверху (под статус-баром)

// Бонусы iPadOS 15
static const CGFloat kBannerCorner     = 20.0;   // Скругление уведомлений
static const CGFloat kHUDCorner        = 20.0;   // Скругление HUD громкости
static const CGFloat kAlertCorner      = 22.0;   // Скругление алертов
// =========================================

// ===== Объявления классов (против ошибок armv7) =====
@interface SBRootFolderView : UIView
- (UIView *)dockView;
@end

@interface SBDockView : UIView
@end

@interface SBFolderBackgroundView : UIView
@end

@interface SBFolderIconBackgroundView : UIView
@end

@interface SBAppSwitcherPageView : UIView
@end

@interface SBAppSwitcherSnapshotView : UIView
@end

@interface SBControlCenterContainerView : UIView
@end

@interface SBControlCenterContentContainerView : UIView
@end

@interface SBLockScreenView : UIView
- (UIScrollView *)scrollView;
@end

@interface SBFLockScreenDateView : UIView
@end

@interface _UIGlintyStringView : UIView
@property (nonatomic, copy) NSString *text;
@end

@interface SBBannerContainerView : UIView
@end

@interface SBHUDView : UIView
@end

@interface _UIAlertControllerView : UIView
@end
// ====================================================


// ===== 1. БЕЛАЯ ПОЛОСА ЖЕСТОВ (Home Indicator) =====
@interface MDBHomeBarViewController : UIViewController
@property (nonatomic, strong) UIView *pillView;
@end

@implementation MDBHomeBarViewController

- (void)viewDidLoad {
    [super viewDidLoad];
    self.view.backgroundColor = [UIColor clearColor];
    self.view.userInteractionEnabled = NO;

    self.pillView = [[UIView alloc] initWithFrame:CGRectZero];
    self.pillView.backgroundColor = [UIColor colorWithWhite:1.0 alpha:0.9];
    self.pillView.autoresizingMask = UIViewAutoresizingNone;
    self.pillView.layer.shadowColor = [UIColor blackColor].CGColor;
    self.pillView.layer.shadowOpacity = 0.28;
    self.pillView.layer.shadowRadius = 2.0;
    self.pillView.layer.shadowOffset = CGSizeMake(0.0, 1.0);
    [self.view addSubview:self.pillView];
}

- (void)viewDidLayoutSubviews {
    [super viewDidLayoutSubviews];
    CGRect b = self.view.bounds;
    CGFloat w = MIN(kBarWidth, b.size.width * 0.45);
    self.pillView.frame = CGRectMake(
        (b.size.width - w) * 0.5,
        b.size.height - kBarBottomGap - kBarHeight,
        w,
        kBarHeight
    );
    self.pillView.layer.cornerRadius = kBarHeight * 0.5;
}

- (BOOL)shouldAutorotate {
    return YES;
}

- (UIInterfaceOrientationMask)supportedInterfaceOrientations {
    return UIInterfaceOrientationMaskAll;
}

@end

static UIWindow *gHomeBarWindow = nil;

static void MDBSetupHomeBar(void) {
    if (gHomeBarWindow) return;

    gHomeBarWindow = [[UIWindow alloc] initWithFrame:[UIScreen mainScreen].bounds];
    gHomeBarWindow.backgroundColor = [UIColor clearColor];
    gHomeBarWindow.userInteractionEnabled = NO;
    gHomeBarWindow.windowLevel = UIWindowLevelStatusBar + 10.0;
    gHomeBarWindow.rootViewController = [[MDBHomeBarViewController alloc] init];
    gHomeBarWindow.hidden = NO;
}

%hook SpringBoard

- (void)applicationDidFinishLaunching:(id)application {
    %orig;
    dispatch_async(dispatch_get_main_queue(), ^{
        MDBSetupHomeBar();
    });
}

%end


// ===== 2. ПЛАВАЮЩИЙ ДОК (ModernDockBar) =====
%hook SBRootFolderView

- (void)layoutSubviews {
    %orig;

    UIView *dock = nil;
    if ([self respondsToSelector:@selector(dockView)]) {
        dock = [self dockView];
    } else {
        @try {
            dock = [self valueForKey:@"_dockView"];
        } @catch (NSException *e) {
            dock = nil;
        }
    }

    if (!dock) return;

    CGRect df = dock.frame;
    CGFloat targetX = kDockSideInset;
    CGFloat targetW = self.bounds.size.width - (kDockSideInset * 2.0);
    CGFloat targetY = self.bounds.size.height - df.size.height - kDockBottomLift;

    if (fabs(df.origin.x - targetX) > 0.5 ||
        fabs(df.size.width - targetW) > 0.5 ||
        fabs(df.origin.y - targetY) > 0.5) {
        dock.frame = CGRectMake(targetX, targetY, targetW, df.size.height);
    }

    dock.layer.cornerRadius = kDockCorner;
    dock.clipsToBounds = YES;
    dock.layer.masksToBounds = YES;
}

%end

%hook SBDockView

- (void)layoutSubviews {
    %orig;

    self.layer.cornerRadius = kDockCorner;
    self.clipsToBounds = YES;
    self.layer.masksToBounds = YES;

    UIView *bg = nil;
    @try {
        bg = [self valueForKey:@"_backgroundView"];
    } @catch (NSException *e) {
        bg = nil;
    }

    if (bg) {
        bg.frame = self.bounds;
        bg.layer.cornerRadius = kDockCorner;
        bg.clipsToBounds = YES;
        bg.layer.masksToBounds = YES;
    }
}

%end


// ===== 3. ПАПКИ iPadOS 15 =====
%hook SBFolderBackgroundView

- (void)layoutSubviews {
    %orig;
    self.layer.cornerRadius = kFolderOpenCorner;
    self.clipsToBounds = YES;
    self.layer.masksToBounds = YES;
}

%end

%hook SBFolderIconBackgroundView

- (void)layoutSubviews {
    %orig;
    self.layer.cornerRadius = kFolderIconCorner;
    self.clipsToBounds = YES;
    self.layer.masksToBounds = YES;
}

%end


// ===== 4. КАРТОЧКИ МНОГОЗАДАЧНОСТИ =====
%hook SBAppSwitcherPageView

- (void)layoutSubviews {
    %orig;
    self.layer.cornerRadius = kCardCorner;
    self.clipsToBounds = YES;
    self.layer.masksToBounds = YES;
    self.layer.borderWidth = 0.5;
    self.layer.borderColor = [UIColor colorWithWhite:1.0 alpha:0.18].CGColor;
}

%end

%hook SBAppSwitcherSnapshotView

- (void)layoutSubviews {
    %orig;
    self.layer.cornerRadius = kCardCorner;
    self.clipsToBounds = YES;
    self.layer.masksToBounds = YES;
}

%end


// ===== 5. ПУНКТ УПРАВЛЕНИЯ СПРАВА СВЕРХУ =====
%hook SBControlCenterContainerView

- (void)layoutSubviews {
    %orig;

    UIView *content = nil;
    @try {
        content = [self valueForKey:@"_contentContainerView"];
    } @catch (NSException *e) {
        content = nil;
    }

    if (!content) return;

    CGRect bounds = self.bounds;
    CGFloat w = MIN(kCCWidth, bounds.size.width - (kCCMarginRight * 2.0));
    CGFloat h = MIN(kCCMaxHeight, bounds.size.height - kCCMarginTop - 40.0);
    CGFloat x = bounds.size.width - w - kCCMarginRight;
    CGFloat y = kCCMarginTop;

    content.frame = CGRectMake(x, y, w, h);
    content.layer.cornerRadius = kCCCorner;
    content.clipsToBounds = YES;
    content.layer.masksToBounds = YES;
    content.layer.borderWidth = 0.5;
    content.layer.borderColor = [UIColor colorWithWhite:1.0 alpha:0.25].CGColor;
}

%end

%hook SBControlCenterContentContainerView

- (void)layoutSubviews {
    %orig;
    self.layer.cornerRadius = kCCCorner;
    self.clipsToBounds = YES;
    self.layer.masksToBounds = YES;
}

%end


// ===== 6. ЭКРАН БЛОКИРОВКИ iPadOS 15 =====
%hook SBLockScreenView

- (void)layoutSubviews {
    %orig;

    // Запрещаем свайп вправо для разблокировки (используется кнопка Home через Activator)
    UIScrollView *sv = nil;
    if ([self respondsToSelector:@selector(scrollView)]) {
        sv = [self scrollView];
    } else {
        @try {
            sv = [self valueForKey:@"_foregroundScrollView"];
        } @catch (NSException *e) {
            sv = nil;
        }
    }

    if (sv && [sv isKindOfClass:[UIScrollView class]]) {
        sv.scrollEnabled = NO;
        sv.bounces = NO;
    }
}

%end

%hook SBFLockScreenDateView

- (void)layoutSubviews {
    %orig;

    // Обновляем стиль часов и даты в духе iPadOS 15
    @try {
        UILabel *timeLabel = [self valueForKey:@"_timeLabel"];
        UILabel *dateLabel = [self valueForKey:@"_dateSubtitleLabel"];

        if (timeLabel && [timeLabel isKindOfClass:[UILabel class]]) {
            timeLabel.font = [UIFont boldSystemFontOfSize:78.0];
            timeLabel.textColor = [UIColor whiteColor];
            timeLabel.layer.shadowColor = [UIColor blackColor].CGColor;
            timeLabel.layer.shadowOpacity = 0.22;
            timeLabel.layer.shadowRadius = 4.0;
            timeLabel.layer.shadowOffset = CGSizeMake(0.0, 2.0);
        }

        if (dateLabel && [dateLabel isKindOfClass:[UILabel class]]) {
            dateLabel.font = [UIFont systemFontOfSize:20.0];
            dateLabel.textColor = [UIColor colorWithWhite:1.0 alpha:0.92];
        }
    } @catch (NSException *e) {
    }
}

%end

%hook _UIGlintyStringView

- (void)setText:(NSString *)text {
    if (text && (
        [[text lowercaseString] containsString:@"slide to unlock"] ||
        [[text lowercaseString] containsString:@"разблокир"]
    )) {
        %orig(@"Press home to unlock");
        return;
    }
    %orig(text);
}

%end


// ===== 7. БОНУСЫ iPadOS 15 (УВЕДОМЛЕНИЯ, HUD, АЛЕРТЫ) =====
%hook SBBannerContainerView

- (void)layoutSubviews {
    %orig;
    self.layer.cornerRadius = kBannerCorner;
    self.clipsToBounds = YES;
    self.layer.masksToBounds = YES;
}

%end

%hook SBHUDView

- (void)layoutSubviews {
    %orig;
    self.layer.cornerRadius = kHUDCorner;
    self.clipsToBounds = YES;
    self.layer.masksToBounds = YES;
}

%end

%hook _UIAlertControllerView

- (void)layoutSubviews {
    %orig;
    self.layer.cornerRadius = kAlertCorner;
    self.clipsToBounds = YES;
    self.layer.masksToBounds = YES;
}

%end