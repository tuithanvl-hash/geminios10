#import <Foundation/Foundation.h>

typedef void (^GeminiCompletion)(NSString * _Nullable reply, NSError * _Nullable error);

@interface GeminiClientAPI : NSObject

+ (void)sendMessages:(NSArray<NSDictionary *> *)messages
              apiKey:(NSString *)apiKey
               model:(NSString *)model
        instructions:(NSString * _Nullable)instructions
          completion:(GeminiCompletion)completion;

@end
