//
//  WKURLScheme.swift
//  FileEditor
//
//  Created by Ran Jun on 2022/10/4.
//

import Foundation
internal import WebKit

class WKURLScheme: NSObject, WKURLSchemeHandler {
    func webView(_ webView: WKWebView, start urlSchemeTask: WKURLSchemeTask) {
//        NSString* scheme = urlSchemeTask.request.URL.scheme.lowercaseString;
//        if ([scheme isEqualToString:@"bltest"]) {
//            NSString *filePath = [[NSBundle mainBundle] pathForResource:@"index.js" ofType:nil];
//            NSData *data = [NSData dataWithContentsOfFile:filePath];
//            NSHTTPURLResponse* response = [[NSHTTPURLResponse alloc] initWithURL:urlSchemeTask.request.URL statusCode:200 HTTPVersion:@"HTTP/1.1" headerFields:@{@"Content-Type" : @"text/plain"}];
//            [urlSchemeTask didReceiveResponse:response];
//            [urlSchemeTask didReceiveData:data];
//            [urlSchemeTask didFinish];
//        }
        let scheme = urlSchemeTask.request.url?.scheme?.lowercased()
        if scheme == "pinduoduo" {
            print("---start--%@", scheme ?? "")
//            if let url = urlSchemeTask.request.url {
//                UIApplication.shared.open(url)
//            }
            
        }
        
    }
    
    func webView(_ webView: WKWebView, stop urlSchemeTask: WKURLSchemeTask) {
        print("--stop---%@", urlSchemeTask.request.url ?? "")
    }
    
}
