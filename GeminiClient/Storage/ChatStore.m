#import "ChatStore.h"

static NSString * const kApiKeyPref = @"gemini_v3_api_key";
static NSString * const kModelPref = @"gemini_v3_model";
static NSString * const kThemeModePref = @"gemini_v3_theme_mode";
static NSString * const kAutoThemePref = @"gemini_v3_auto_theme";
static NSString * const kAccentPref = @"gemini_v3_accent";
static NSString * const kChatThemePref = @"gemini_v3_chat_theme";
static NSString * const kIconStylePref = @"gemini_v3_icon_style";
static NSString * const kChatsPref = @"gemini_v3_chats";
static NSString * const kActiveIdPref = @"gemini_v3_active_id";

@implementation ChatStore

+ (NSUserDefaults *)ud {
    return [NSUserDefaults standardUserDefaults];
}

+ (NSString *)apiKey {
    return [[self ud] stringForKey:kApiKeyPref] ?: @"";
}

+ (void)setApiKey:(NSString *)apiKey {
    NSString *clean = [apiKey stringByTrimmingCharactersInSet:[NSCharacterSet whitespaceAndNewlineCharacterSet]];
    [[self ud] setObject:(clean ?: @"") forKey:kApiKeyPref];
    [[self ud] synchronize];
}

+ (NSString *)modelName {
    NSString *m = [[self ud] stringForKey:kModelPref];
    return (m.length > 0) ? m : @"gemini-2.5-flash-lite";
}

+ (void)setModelName:(NSString *)modelName {
    [[self ud] setObject:(modelName.length > 0 ? modelName : @"gemini-2.5-flash-lite") forKey:kModelPref];
    [[self ud] synchronize];
}

+ (NSString *)themeMode {
    NSString *t = [[self ud] stringForKey:kThemeModePref];
    return (t.length > 0) ? t : @"dark";
}

+ (void)setThemeMode:(NSString *)mode {
    [[self ud] setObject:(mode.length > 0 ? mode : @"dark") forKey:kThemeModePref];
    [[self ud] synchronize];
}

+ (BOOL)autoTheme {
    return [[self ud] boolForKey:kAutoThemePref];
}

+ (void)setAutoTheme:(BOOL)autoTheme {
    [[self ud] setBool:autoTheme forKey:kAutoThemePref];
    [[self ud] synchronize];
}

+ (NSString *)accentName {
    NSString *a = [[self ud] stringForKey:kAccentPref];
    return (a.length > 0) ? a : @"Default";
}

+ (void)setAccentName:(NSString *)accentName {
    [[self ud] setObject:(accentName.length > 0 ? accentName : @"Default") forKey:kAccentPref];
    [[self ud] synchronize];
}

+ (NSString *)chatThemeName {
    NSString *c = [[self ud] stringForKey:kChatThemePref];
    return (c.length > 0) ? c : @"Dopamine";
}

+ (void)setChatThemeName:(NSString *)themeName {
    [[self ud] setObject:(themeName.length > 0 ? themeName : @"Dopamine") forKey:kChatThemePref];
    [[self ud] synchronize];
}

+ (NSString *)appIconStyle {
    NSString *s = [[self ud] stringForKey:kIconStylePref];
    return (s.length > 0) ? s : @"Default · Light";
}

+ (void)setAppIconStyle:(NSString *)iconStyle {
    [[self ud] setObject:(iconStyle.length > 0 ? iconStyle : @"Default · Light") forKey:kIconStylePref];
    [[self ud] synchronize];
}

+ (NSMutableArray *)loadChats {
    NSArray *raw = [[self ud] arrayForKey:kChatsPref];
    if (![raw isKindOfClass:[NSArray class]]) return [NSMutableArray array];
    NSMutableArray *list = [NSMutableArray arrayWithCapacity:raw.count];
    for (id item in raw) {
        if ([item isKindOfClass:[NSDictionary class]]) {
            NSMutableDictionary *d = [item mutableCopy];
            NSArray *msgs = d[@"messages"];
            d[@"messages"] = [msgs isKindOfClass:[NSArray class]] ? [msgs mutableCopy] : [NSMutableArray array];
            [list addObject:d];
        }
    }
    return list;
}

+ (void)saveChats:(NSArray *)chats {
    [[self ud] setObject:(chats ?: @[]) forKey:kChatsPref];
    [[self ud] synchronize];
}

+ (NSString *)activeChatId {
    return [[self ud] stringForKey:kActiveIdPref];
}

+ (void)setActiveChatId:(NSString *)chatId {
    if (chatId.length > 0) [[self ud] setObject:chatId forKey:kActiveIdPref];
    else [[self ud] removeObjectForKey:kActiveIdPref];
    [[self ud] synchronize];
}

+ (NSMutableDictionary *)createNewChat {
    NSString *cid = [NSString stringWithFormat:@"c_%ld_%u", (long)[[NSDate date] timeIntervalSince1970], arc4random_uniform(9000) + 1000];
    return [@{
        @"id": cid,
        @"title": @"Trò chuyện mới",
        @"messages": [NSMutableArray array]
    } mutableCopy];
}

@end
