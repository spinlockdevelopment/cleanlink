#import <AppKit/AppKit.h>
#import <Foundation/Foundation.h>

static NSString *const DefaultShortcutName = @"Clean Link";

static void Log(NSString *message) {
    NSString *timestamp = [[NSISO8601DateFormatter new] stringFromDate:[NSDate date]];
    fprintf(stderr, "[%s] %s\n", timestamp.UTF8String, message.UTF8String);
}

static NSString *WebURLFromString(NSString *rawValue) {
    if (rawValue == nil) return nil;

    NSString *value = [rawValue stringByTrimmingCharactersInSet:
        [NSCharacterSet whitespaceAndNewlineCharacterSet]];
    NSURLComponents *components = [NSURLComponents componentsWithString:value];
    NSString *scheme = components.scheme.lowercaseString;

    if (value.length == 0 || components.host.length == 0 ||
        !([scheme isEqualToString:@"http"] || [scheme isEqualToString:@"https"])) {
        return nil;
    }
    return value;
}

static NSString *WebURLFromPasteboard(NSPasteboard *pasteboard) {
    NSString *rawValue = [pasteboard stringForType:NSPasteboardTypeURL];
    if (rawValue == nil) {
        rawValue = [pasteboard stringForType:NSPasteboardTypeString];
    }
    return WebURLFromString(rawValue);
}

static BOOL RunShortcut(NSString *shortcutName, NSString *input) {
    NSString *filename = [NSString stringWithFormat:@"clean-link-%@.txt", NSUUID.UUID.UUIDString];
    NSURL *inputFile = [NSURL fileURLWithPath:
        [NSTemporaryDirectory() stringByAppendingPathComponent:filename]];
    NSError *error = nil;

    if (![input writeToURL:inputFile atomically:YES encoding:NSUTF8StringEncoding error:&error]) {
        Log([NSString stringWithFormat:@"Could not create shortcut input: %@", error.localizedDescription]);
        return NO;
    }

    NSTask *task = [NSTask new];
    task.executableURL = [NSURL fileURLWithPath:@"/usr/bin/shortcuts"];
    task.arguments = @[@"run", shortcutName, @"--input-path", inputFile.path];

    NSPipe *errors = [NSPipe pipe];
    task.standardOutput = NSFileHandle.fileHandleWithNullDevice;
    task.standardError = errors;

    BOOL launched = [task launchAndReturnError:&error];
    if (launched) [task waitUntilExit];

    [[NSFileManager defaultManager] removeItemAtURL:inputFile error:nil];

    if (!launched) {
        Log([NSString stringWithFormat:@"Could not run shortcut: %@", error.localizedDescription]);
        return NO;
    }
    if (task.terminationStatus != 0) {
        NSData *data = [errors.fileHandleForReading readDataToEndOfFile];
        NSString *message = [[NSString alloc] initWithData:data encoding:NSUTF8StringEncoding];
        Log([NSString stringWithFormat:@"Shortcut failed (status %d): %@",
             task.terminationStatus,
             [message stringByTrimmingCharactersInSet:NSCharacterSet.whitespaceAndNewlineCharacterSet]]);
        return NO;
    }

    Log([NSString stringWithFormat:@"Cleaned copied URL with %@", shortcutName]);
    return YES;
}

static int RunSelfTest(void) {
    NSArray<NSArray *> *cases = @[
        @[@"https://example.com/page?utm_source=test", @YES],
        @[@"http://example.com", @YES],
        @[@"mailto:person@example.com", @NO],
        @[@"some ordinary text", @NO]
    ];

    for (NSArray *testCase in cases) {
        BOOL actual = WebURLFromString(testCase[0]) != nil;
        if (actual != [testCase[1] boolValue]) {
            Log([NSString stringWithFormat:@"Self-test failed for: %@", testCase[0]]);
            return 1;
        }
    }

    puts("All clipboard URL recognition tests passed.");
    return 0;
}

int main(int argc, const char *argv[]) {
    @autoreleasepool {
        NSString *shortcutName = DefaultShortcutName;
        BOOL runOnce = NO;

        for (int index = 1; index < argc; index++) {
            NSString *argument = [NSString stringWithUTF8String:argv[index]];
            if ([argument isEqualToString:@"--self-test"]) {
                return RunSelfTest();
            } else if ([argument isEqualToString:@"--once"]) {
                runOnce = YES;
            } else if ([argument isEqualToString:@"--shortcut-name"]) {
                if (++index >= argc) {
                    Log(@"--shortcut-name requires a value");
                    return 2;
                }
                shortcutName = [NSString stringWithUTF8String:argv[index]];
            } else {
                Log([NSString stringWithFormat:@"Unknown argument: %@", argument]);
                return 2;
            }
        }

        NSPasteboard *pasteboard = NSPasteboard.generalPasteboard;

        if (runOnce) {
            NSString *input = WebURLFromPasteboard(pasteboard);
            if (input == nil) {
                puts("Clipboard does not contain an HTTP or HTTPS URL.");
                return 0;
            }
            return RunShortcut(shortcutName, input) ? 0 : 1;
        }

        __block NSInteger observedChangeCount = pasteboard.changeCount;
        Log([NSString stringWithFormat:@"Monitoring clipboard for URLs; shortcut=%@", shortcutName]);

        [NSTimer scheduledTimerWithTimeInterval:0.35 repeats:YES block:^(NSTimer *timer) {
            NSInteger currentChangeCount = pasteboard.changeCount;
            if (currentChangeCount == observedChangeCount) return;
            observedChangeCount = currentChangeCount;

            NSString *input = WebURLFromPasteboard(pasteboard);
            if (input == nil) return;

            RunShortcut(shortcutName, input);

            // Set Clipboard inside the shortcut changes the pasteboard again.
            // Absorb that update so the monitor can never invoke itself in a loop.
            observedChangeCount = pasteboard.changeCount;
        }];

        [NSRunLoop.mainRunLoop run];
    }
    return 0;
}
