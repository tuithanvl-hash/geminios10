#import <Foundation/Foundation.h>

@interface ChatStore : NSObject

+ (NSString *)apiKey;
+ (void)setApiKey:(NSString *)apiKey;

+ (NSString *)modelName;
+ (void)setModelName:(NSString *)modelName;

+ (NSMutableArray *)loadChats;
+ (void)saveChats:(NSArray *)chats;

+ (NSString *)activeChatId;
+ (void)setActiveChatId:(NSString *)chatId;

+ (NSMutableDictionary *)createNewChat;

@end
