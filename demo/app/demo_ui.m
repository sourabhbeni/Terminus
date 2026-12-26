#import <UIKit/UIKit.h>

#import "bridging_header.h"

static NSString *DemoPhaseTitle(DemoPhase phase)
{
    switch (phase) {
        case DemoPhaseIdle: return @"EXPLOIT";
        case DemoPhaseFailed: return @"failed — reboot and try again";
        case DemoPhaseKASLR: return @"defeating kASLR...";
        case DemoPhaseExploit: return @"running exploit...";
        case DemoPhaseFind: return @"finding SpringBoard...";
        case DemoPhaseRemoteCall: return @"remotecalling... (1/3)";
        case DemoPhaseRemoteCall2: return @"remotecalling... (2/3)";
        case DemoPhaseRemoteCall3: return @"remotecalling... (3/3)";
        case DemoPhaseDone: return @"done!";
    }
    return @"EXPLOIT";
}

static BOOL DemoPhaseIsEnabled(DemoPhase phase)
{
    return phase == DemoPhaseIdle || phase == DemoPhaseDone ||
        phase == DemoPhaseFailed;
}

static NSString *DemoLogPath(void)
{
    return [NSHomeDirectory() stringByAppendingPathComponent:@"Documents/Demo.log"];
}

@interface DemoViewController : UIViewController

@property (nonatomic, strong) UIButton *runButton;
@property (nonatomic, strong) UITextView *logView;
@property (nonatomic, strong) NSTimer *logTimer;
@property (nonatomic, copy) NSString *lastLogText;
@property (nonatomic, assign) DemoPhase phase;
@property (nonatomic, assign) BOOL autoRunScheduled;

@end

@implementation DemoViewController

- (instancetype)init
{
    self = [super initWithNibName:nil bundle:nil];
    if (self) {
        self.title = [NSBundle.mainBundle
            objectForInfoDictionaryKey:@"CFBundleDisplayName"] ?: @"17pro-poc";
    }
    return self;
}

- (void)viewDidLoad
{
    [super viewDidLoad];
    self.view.backgroundColor = UIColor.systemBackgroundColor;

    UITextView *logView = [[UITextView alloc] init];
    logView.translatesAutoresizingMaskIntoConstraints = NO;
    logView.editable = NO;
    logView.selectable = YES;
    logView.alwaysBounceVertical = YES;
    logView.font = [UIFont monospacedSystemFontOfSize:11.0
                                       weight:UIFontWeightRegular];
    logView.textColor = UIColor.labelColor;
    logView.backgroundColor = UIColor.secondarySystemBackgroundColor;
    logView.textContainerInset = UIEdgeInsetsMake(8, 8, 8, 8);
    logView.layer.cornerRadius = 8;
    logView.layer.borderWidth = 0.5;
    logView.layer.borderColor = UIColor.separatorColor.CGColor;
    logView.autocorrectionType = UITextAutocorrectionTypeNo;
    logView.autocapitalizationType = UITextAutocapitalizationTypeNone;
    [self.view addSubview:logView];
    self.logView = logView;

    UIButton *button = [UIButton buttonWithType:UIButtonTypeCustom];
    button.translatesAutoresizingMaskIntoConstraints = NO;
    button.titleLabel.font = [UIFont systemFontOfSize:20.0
                                  weight:UIFontWeightBold];
    button.titleLabel.adjustsFontSizeToFitWidth = YES;
    button.titleLabel.minimumScaleFactor = 0.55;
    button.layer.cornerRadius = 14;
    button.clipsToBounds = YES;
    [button setTitleColor:UIColor.whiteColor
                 forState:UIControlStateNormal];
    [button setTitleColor:UIColor.labelColor
                 forState:UIControlStateDisabled];
    [button addTarget:self action:@selector(run)
        forControlEvents:UIControlEventTouchUpInside];
    [self.view addSubview:button];
    self.runButton = button;

    UILayoutGuide *safe = self.view.safeAreaLayoutGuide;
    [NSLayoutConstraint activateConstraints:@[
        [logView.topAnchor constraintEqualToAnchor:safe.topAnchor
                                            constant:12],
        [logView.leadingAnchor constraintEqualToAnchor:safe.leadingAnchor
                                               constant:12],
        [logView.trailingAnchor constraintEqualToAnchor:safe.trailingAnchor
                                                constant:-12],
        [logView.bottomAnchor constraintEqualToAnchor:button.topAnchor
                                               constant:-12],
        [button.leadingAnchor constraintEqualToAnchor:safe.leadingAnchor
                                              constant:16],
        [button.trailingAnchor constraintEqualToAnchor:safe.trailingAnchor
                                                constant:-16],
        [button.bottomAnchor constraintEqualToAnchor:safe.bottomAnchor
                                             constant:-12],
        [button.heightAnchor constraintEqualToConstant:68],
    ]];

    [self applyPhase:DemoPhaseIdle];
}

- (void)viewWillAppear:(BOOL)animated
{
    [super viewWillAppear:animated];
    [self reloadLog];
    if (self.logTimer) {
        return;
    }
    __weak typeof(self) weakSelf = self;
    self.logTimer = [NSTimer scheduledTimerWithTimeInterval:0.25
                                                     repeats:YES
                                                       block:^(NSTimer *timer) {
        (void)timer;
        [weakSelf reloadLog];
    }];
}

- (void)viewWillDisappear:(BOOL)animated
{
    [super viewWillDisappear:animated];
    [self.logTimer invalidate];
    self.logTimer = nil;
}

- (void)dealloc
{
    [self.logTimer invalidate];
}

- (void)viewDidAppear:(BOOL)animated
{
    [super viewDidAppear:animated];
    if (self.autoRunScheduled ||
        ![NSProcessInfo.processInfo.arguments containsObject:@"--auto-run"]) {
        return;
    }
    self.autoRunScheduled = YES;
    DemoLog(@"UI --auto-run requested");
    __weak typeof(self) weakSelf = self;
    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(0.5 * NSEC_PER_SEC)),
                   dispatch_get_main_queue(), ^{
        [weakSelf run];
    });
}

- (void)reloadLog
{
    NSString *text = [NSString stringWithContentsOfFile:DemoLogPath()
        encoding:NSUTF8StringEncoding error:nil] ?: @"";
    if (!text.length) {
        text = @"Detailed logs will appear here when EXPLOIT runs.";
    }
    if ([text isEqualToString:(self.lastLogText ?: @"")]) {
        return;
    }
    self.lastLogText = text;
    self.logView.text = text;
    [self.logView layoutIfNeeded];
    if (text.length) {
        [self.logView scrollRangeToVisible:NSMakeRange(text.length - 1, 1)];
    }
}

- (void)applyPhase:(DemoPhase)phase
{
    self.phase = phase;
    BOOL enabled = DemoPhaseIsEnabled(phase);
    self.runButton.enabled = enabled;
    [self.runButton setTitle:DemoPhaseTitle(phase) forState:UIControlStateNormal];
    self.runButton.backgroundColor = enabled ? UIColor.systemBlueColor :
        UIColor.tertiarySystemFillColor;
    DemoLog([NSString stringWithFormat:@"UI phase=%ld (%@)",
        (long)phase, DemoPhaseTitle(phase)]);
    [self reloadLog];
}

- (void)run
{
    if (!DemoPhaseIsEnabled(self.phase)) {
        return;
    }
    DemoLog(@"UI EXPLOIT button pressed");
    [self applyPhase:DemoPhaseKASLR];
    UIApplication.sharedApplication.idleTimerDisabled = YES;
    __weak typeof(self) weakSelf = self;
    RemoteCallRun(^(DemoPhase phase) {
        dispatch_async(dispatch_get_main_queue(), ^{
            DemoViewController *strongSelf = weakSelf;
            if (!strongSelf) return;
            [strongSelf applyPhase:phase];
            if (phase == DemoPhaseFailed) {
                UIApplication.sharedApplication.idleTimerDisabled = NO;
            } else if (phase == DemoPhaseDone) {
                // Drop to the Home Screen so the SpringBoard overlay remains.
                dispatch_after(dispatch_time(DISPATCH_TIME_NOW,
                        (int64_t)(1.0 * NSEC_PER_SEC)),
                    dispatch_get_main_queue(), ^{
                        [UIApplication.sharedApplication
                            performSelector:NSSelectorFromString(@"suspend")];
                        dispatch_after(dispatch_time(DISPATCH_TIME_NOW,
                                (int64_t)(0.5 * NSEC_PER_SEC)),
                            dispatch_get_main_queue(), ^{
                                exit(0);
                            });
                    });
            }
        });
    });
}

@end

@interface DemoAppDelegate : UIResponder <UIApplicationDelegate>
@end

@implementation DemoAppDelegate

- (BOOL)application:(UIApplication *)application
    didFinishLaunchingWithOptions:(NSDictionary *)launchOptions
{
    (void)application;
    (void)launchOptions;
    return YES;
}

@end

@interface DemoSceneDelegate : UIResponder <UIWindowSceneDelegate>

@property (nonatomic, strong) UIWindow *window;

@end

@implementation DemoSceneDelegate

- (void)scene:(UIScene *)scene
    willConnectToSession:(UISceneSession *)session
    options:(UISceneConnectionOptions *)connectionOptions
{
    (void)session;
    (void)connectionOptions;
    if (![scene isKindOfClass:UIWindowScene.class]) {
        return;
    }
    self.window = [[UIWindow alloc] initWithWindowScene:(UIWindowScene *)scene];
    self.window.rootViewController = [[UINavigationController alloc]
        initWithRootViewController:[DemoViewController new]];
    [self.window makeKeyAndVisible];
}

@end

int main(int argc, char *argv[])
{
    @autoreleasepool {
        return UIApplicationMain(argc, argv, nil,
                                 NSStringFromClass(DemoAppDelegate.class));
    }
}
