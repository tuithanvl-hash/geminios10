#import <Foundation/Foundation.h>

@interface ChatStore : NSObject

+ (NSString *)apiKey;
+ (void)setApiKey:(NSString *)apiKey;

+ (NSString *)modelName;
+ (void)setModelName:(NSString *)modelName;

+ (NSString *)chatInstructions;
+ (void)setChatInstructions:(NSString *)instructions;

+ (NSString *)themeMode;
+ (void)setThemeMode:(NSString *)mode;

+ (BOOL)autoTheme;
+ (void)setAutoTheme:(BOOL)autoTheme;

+ (NSString *)accentName;
+ (void)setAccentName:(NSString *)accentName;

+ (NSString *)chatThemeName;
+ (void)setChatThemeName:(NSString *)themeName;

+ (NSString *)appIconStyle;
+ (void)setAppIconStyle:(NSString *)iconStyle;

+ (NSMutableArray *)loadChats;
+ (void)saveChats:(NSArray *)chats;

+ (NSString *)activeChatId;
+ (void)setActiveChatId:(NSString *)chatId;

+ (NSMutableDictionary *)createNewChat;

+ (NSString *)savePickedImageData:(NSData *)imageData;
+ (NSData *)loadImageDataForName:(NSString *)fileName;

@end
