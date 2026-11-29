#import "GeminiClientAPI.h"
#import "ChatStore.h"

@implementation GeminiClientAPI

+ (void)sendMessages:(NSArray<NSDictionary *> *)messages
              apiKey:(NSString *)apiKey
               model:(NSString *)model
        instructions:(NSString * _Nullable)instructions
          completion:(GeminiCompletion)completion {
    NSString *cleanKey = [apiKey stringByTrimmingCharactersInSet:[NSCharacterSet whitespaceAndNewlineCharacterSet]];
    if (cleanKey.length == 0) {
        NSError *err = [NSError errorWithDomain:@"GeminiClientError"
                                           code:401
                                       userInfo:@{NSLocalizedDescriptionKey: @"Chưa dán API Key. Vào Settings để dán Gemini API Key."}];
        if (completion) completion(nil, err);
        return;
    }

    NSString *cleanModel = (model.length > 0) ? model : @"gemini-flash-lite-latest";
    NSString *encodedModel = [cleanModel stringByAddingPercentEncodingWithAllowedCharacters:[NSCharacterSet URLPathAllowedCharacterSet]];
    NSString *encodedKey = [cleanKey stringByAddingPercentEncodingWithAllowedCharacters:[NSCharacterSet URLQueryAllowedCharacterSet]];
    NSString *urlStr = [NSString stringWithFormat:@"https://generativelanguage.googleapis.com/v1beta/models/%@:generateContent?key=%@", encodedModel, encodedKey];
    NSURL *url = [NSURL URLWithString:urlStr];

    NSMutableArray *contents = [NSMutableArray arrayWithCapacity:messages.count];
    for (NSDictionary *m in messages) {
        NSString *role = [m[@"role"] isEqualToString:@"assistant"] ? @"model" : @"user";
        NSString *text = m[@"text"] ?: @"";
        NSString *imgName = m[@"imageName"] ?: @"";
        NSMutableArray *parts = [NSMutableArray array];

        if (imgName.length > 0) {
            NSData *imgData = [ChatStore loadImageDataForName:imgName];
            if (imgData.length > 0) {
                NSString *b64 = [imgData base64EncodedStringWithOptions:0];
                [parts addObject:@{
                    @"inline_data": @{
                        @"mime_type": @"image/jpeg",
                        @"data": b64
                    }
                }];
            }
        }
        if (text.length > 0) {
            [parts addObject:@{ @"text": text }];
        } else if (parts.count > 0) {
            [parts addObject:@{ @"text": @"Mô tả và phân tích hình ảnh này." }];
        }

        if (parts.count > 0) {
            [contents addObject:@{ @"role": role, @"parts": parts }];
        }
    }

    NSMutableDictionary *payload = [NSMutableDictionary dictionaryWithDictionary:@{ @"contents": contents }];
    NSString *cleanInst = [instructions stringByTrimmingCharactersInSet:[NSCharacterSet whitespaceAndNewlineCharacterSet]];
    if (cleanInst.length > 0 && ![cleanInst isEqualToString:@"Using the general assistant style."]) {
        payload[@"system_instruction"] = @{
            @"parts": @[ @{ @"text": cleanInst } ]
        };
    }

    NSError *jsonErr = nil;
    NSData *bodyData = [NSJSONSerialization dataWithJSONObject:payload options:0 error:&jsonErr];
    if (!bodyData) {
        if (completion) completion(nil, jsonErr);
        return;
    }

    NSMutableURLRequest *req = [NSMutableURLRequest requestWithURL:url cachePolicy:NSURLRequestReloadIgnoringLocalCacheData timeoutInterval:60.0];
    [req setHTTPMethod:@"POST"];
    [req setValue:@"application/json; charset=utf-8" forHTTPHeaderField:@"Content-Type"];
    [req setHTTPBody:bodyData];

    NSURLSession *session = [NSURLSession sessionWithConfiguration:[NSURLSessionConfiguration defaultSessionConfiguration]];
    NSURLSessionDataTask *task = [session dataTaskWithRequest:req completionHandler:^(NSData * _Nullable data, NSURLResponse * _Nullable response, NSError * _Nullable error) {
        dispatch_async(dispatch_get_main_queue(), ^{
            if (error) {
                if (completion) completion(nil, error);
                return;
            }
            if (!data) {
                if (completion) completion(nil, [NSError errorWithDomain:@"GeminiClientError" code:-1 userInfo:@{NSLocalizedDescriptionKey: @"Không nhận được dữ liệu."}]);
                return;
            }
            NSError *parseErr = nil;
            id json = [NSJSONSerialization JSONObjectWithData:data options:0 error:&parseErr];
            if (![json isKindOfClass:[NSDictionary class]]) {
                if (completion) completion(nil, parseErr ?: [NSError errorWithDomain:@"GeminiClientError" code:-2 userInfo:@{NSLocalizedDescriptionKey: @"JSON không hợp lệ."}]);
                return;
            }
            NSDictionary *dict = (NSDictionary *)json;
            NSHTTPURLResponse *httpResp = (NSHTTPURLResponse *)response;
            if (httpResp.statusCode < 200 || httpResp.statusCode >= 300 || dict[@"error"]) {
                NSString *msg = dict[@"error"][@"message"] ?: [NSString stringWithFormat:@"HTTP %ld", (long)httpResp.statusCode];
                if (completion) completion(nil, [NSError errorWithDomain:@"GeminiClientError" code:httpResp.statusCode userInfo:@{NSLocalizedDescriptionKey: msg}]);
                return;
            }
            NSArray *candidates = dict[@"candidates"];
            NSMutableString *out = [NSMutableString string];
            if ([candidates isKindOfClass:[NSArray class]] && candidates.count > 0) {
                NSArray *parts = candidates.firstObject[@"content"][@"parts"];
                if ([parts isKindOfClass:[NSArray class]]) {
                    for (NSDictionary *p in parts) {
                        if ([p[@"text"] isKindOfClass:[NSString class]]) {
                            [out appendString:p[@"text"]];
                        }
                    }
                }
            }
            NSString *trimmed = [out stringByTrimmingCharactersInSet:[NSCharacterSet whitespaceAndNewlineCharacterSet]];
            if (completion) completion(trimmed.length > 0 ? trimmed : @"Không có nội dung phản hồi.", nil);
        });
    }];
    [task resume];
}

@end
