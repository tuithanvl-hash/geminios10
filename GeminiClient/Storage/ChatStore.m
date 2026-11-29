#import "ChatStore.h"

static NSString * const kApiKeyPref = @"gemini_native_api_key_v1";
static NSString * const kModelPref = @"gemini_native_model_v1";
static NSString * const kChatsPref = @"gemini_native_chats_v1";
static NSString * const kActiveIdPref = @"gemini_native_active_id_v1";

@implementation ChatStore

+ (NSString *)apiKey {
    NSString *v = [[NSUserDefaults standardUserDefaults] stringForKey:kApiKeyPref];
    return v ?: @"";
}

+ (void)setApiKey:(NSString *)apiKey {
    NSString *clean = [apiKey stringByTrimmingCharactersInSet:[NSCharacterSet whitespaceAndNewlineCharacterSet]];
    [[NSUserDefaults standardUserDefaults] setObject:(clean ?: @"") forKey:kApiKeyPref];
    [[NSUserDefaults standardUserDefaults] synchronize];
}

+ (NSString *)modelName {
    NSString *m = [[NSUserDefaults standardUserDefaults] stringForKey:kModelPref];
    return (m.length > 0) ? m : @"gemini-2.5-flash";
}

+ (void)setModelName:(NSString *)modelName {
    NSString *clean = (modelName.length > 0) ? modelName : @"gemini-2.5-flash";
    [[NSUserDefaults standardUserDefaults] setObject:clean forKey:kModelPref];
    [[NSUserDefaults standardUserDefaults] synchronize];
}

+ (NSMutableArray *)loadChats {
    NSArray *raw = [[NSUserDefaults standardUserDefaults] arrayForKey:kChatsPref];
    if (![raw isKindOfClass:[NSArray class]]) {
        return [NSMutableArray array];
    }
    NSMutableArray *result = [NSMutableArray arrayWithCapacity:raw.count];
    for (id item in raw) {
        if ([item isKindOfClass:[NSDictionary class]]) {
            NSMutableDictionary *chat = [item mutableCopy];
            NSArray *msgs = chat[@"messages"];
            chat[@"messages"] = [msgs isKindOfClass:[NSArray class]] ? [msgs mutableCopy] : [NSMutableArray array];
            [result addObject:chat];
        }
    }
    return result;
}

+ (void)saveChats:(NSArray *)chats {
    [[NSUserDefaults standardUserDefaults] setObject:(chats ?: @[]) forKey:kChatsPref];
    [[NSUserDefaults standardUserDefaults] synchronize];
}

+ (NSString *)activeChatId {
    return [[NSUserDefaults standardUserDefaults] stringForKey:kActiveIdPref];
}

+ (void)setActiveChatId:(NSString *)chatId {
    if (chatId.length > 0) {
        [[NSUserDefaults standardUserDefaults] setObject:chatId forKey:kActiveIdPref];
    } else {
        [[NSUserDefaults standardUserDefaults] removeObjectForKey:kActiveIdPref];
    }
    [[NSUserDefaults standardUserDefaults] synchronize];
}

+ (NSMutableDictionary *)createNewChat {
    NSString *cid = [NSString stringWithFormat:@"chat_%ld_%u", (long)[[NSDate date] timeIntervalSince1970], arc4random_uniform(9000) + 1000];
    return [@{
        @"id": cid,
        @"title": @"Tro chuyen moi",
        @"messages": [NSMutableArray array]
    } mutableCopy];
}

@end
