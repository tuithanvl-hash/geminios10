#import "GeminiClientAPI.h"

@implementation GeminiClientAPI

+ (void)sendMessages:(NSArray<NSDictionary *> *)messages
              apiKey:(NSString *)apiKey
               model:(NSString *)model
          completion:(GeminiCompletion)completion {
    NSString *cleanKey = [apiKey stringByTrimmingCharactersInSet:[NSCharacterSet whitespaceAndNewlineCharacterSet]];
    if (cleanKey.length == 0) {
        NSError *err = [NSError errorWithDomain:@"GeminiClientError"
                                           code:401
                                       userInfo:@{NSLocalizedDescriptionKey: @"Chua dan API Key. Hay bam Cai dat de dan API Key."}];
        if (completion) completion(nil, err);
        return;
    }

    NSString *cleanModel = (model.length > 0) ? model : @"gemini-2.5-flash";
    NSString *encodedModel = [cleanModel stringByAddingPercentEncodingWithAllowedCharacters:[NSCharacterSet URLPathAllowedCharacterSet]];
    NSString *encodedKey = [cleanKey stringByAddingPercentEncodingWithAllowedCharacters:[NSCharacterSet URLQueryAllowedCharacterSet]];
    NSString *urlString = [NSString stringWithFormat:@"https://generativelanguage.googleapis.com/v1beta/models/%@:generateContent?key=%@", encodedModel, encodedKey];
    NSURL *url = [NSURL URLWithString:urlString];

    NSMutableArray *contents = [NSMutableArray arrayWithCapacity:messages.count];
    for (NSDictionary *m in messages) {
        NSString *role = [m[@"role"] isEqualToString:@"assistant"] ? @"model" : @"user";
        NSString *text = m[@"text"] ?: @"";
        [contents addObject:@{
            @"role": role,
            @"parts": @[ @{ @"text": text } ]
        }];
    }

    NSDictionary *payload = @{ @"contents": contents };
    NSError *jsonErr = nil;
    NSData *bodyData = [NSJSONSerialization dataWithJSONObject:payload options:0 error:&jsonErr];
    if (!bodyData) {
        if (completion) completion(nil, jsonErr);
        return;
    }

    NSMutableURLRequest *req = [NSMutableURLRequest requestWithURL:url cachePolicy:NSURLRequestReloadIgnoringLocalCacheData timeoutInterval:45.0];
    [req setHTTPMethod:@"POST"];
    [req setValue:@"application/json; charset=utf-8" forHTTPHeaderField:@"Content-Type"];
    [req setHTTPBody:bodyData];

    NSURLSessionConfiguration *cfg = [NSURLSessionConfiguration defaultSessionConfiguration];
    NSURLSession *session = [NSURLSession sessionWithConfiguration:cfg];

    NSURLSessionDataTask *task = [session dataTaskWithRequest:req completionHandler:^(NSData * _Nullable data, NSURLResponse * _Nullable response, NSError * _Nullable error) {
        dispatch_async(dispatch_get_main_queue(), ^{
            if (error) {
                if (completion) completion(nil, error);
                return;
            }
            if (!data) {
                NSError *emptyErr = [NSError errorWithDomain:@"GeminiClientError" code:-1 userInfo:@{NSLocalizedDescriptionKey: @"Khong nhan duoc du lieu tu may chu."}];
                if (completion) completion(nil, emptyErr);
                return;
            }

            NSError *parseErr = nil;
            id json = [NSJSONSerialization JSONObjectWithData:data options:0 error:&parseErr];
            if (![json isKindOfClass:[NSDictionary class]]) {
                if (completion) completion(nil, parseErr ?: [NSError errorWithDomain:@"GeminiClientError" code:-2 userInfo:@{NSLocalizedDescriptionKey: @"Phan hoi JSON khong hop le."}]);
                return;
            }

            NSDictionary *dict = (NSDictionary *)json;
            NSHTTPURLResponse *httpResp = (NSHTTPURLResponse *)response;
            if (httpResp.statusCode < 200 || httpResp.statusCode >= 300 || dict[@"error"]) {
                NSString *apiMsg = dict[@"error"][@"message"];
                if (![apiMsg isKindOfClass:[NSString class]] || apiMsg.length == 0) {
                    apiMsg = [NSString stringWithFormat:@"HTTP %ld", (long)httpResp.statusCode];
                }
                NSError *httpErr = [NSError errorWithDomain:@"GeminiClientError" code:httpResp.statusCode userInfo:@{NSLocalizedDescriptionKey: apiMsg}];
                if (completion) completion(nil, httpErr);
                return;
            }

            NSArray *candidates = dict[@"candidates"];
            NSMutableString *replyText = [NSMutableString string];
            if ([candidates isKindOfClass:[NSArray class]] && candidates.count > 0) {
                NSDictionary *first = candidates.firstObject;
                NSArray *parts = first[@"content"][@"parts"];
                if ([parts isKindOfClass:[NSArray class]]) {
                    for (NSDictionary *p in parts) {
                        NSString *t = p[@"text"];
                        if ([t isKindOfClass:[NSString class]]) {
                            [replyText appendString:t];
                        }
                    }
                }
            }

            NSString *finalText = [replyText stringByTrimmingCharactersInSet:[NSCharacterSet whitespaceAndNewlineCharacterSet]];
            if (completion) {
                completion(finalText.length > 0 ? finalText : @"Khong co noi dung phan hoi.", nil);
            }
        });
    }];

    [task resume];
}

@end
