//
//  String+Extension.swift
//  FileEditor
//
//  Created by Ran Jun on 2022/9/4.
//

import Foundation
import CommonCrypto
import CryptoSwift

extension String {
    var toMd5: String {
        return self.md5()
    }
    var utf8Data: Data {
        return data(using: .utf8)!
    }
    
    var json: [String: Any]? {
        let array = try?JSONSerialization.jsonObject(with: self.utf8Data, options: .mutableContainers)
        
        return array as? [String: Any]
    }
    
    func aesEncrypt(key:String, iv:String) -> String? {
        let keyArr: Array<UInt8> = Array(key.utf8)
        let ivArr: Array<UInt8> = Array(iv.utf8)
        
        var encrypted: String?
        do {
            let enc = try AES(key: keyArr, blockMode: CBC(iv: ivArr), padding: .pkcs7).encrypt(self.bytes)
            encrypted = Data(enc).toHexString()
        } catch {
            
        }
        return encrypted
    }
    func aesDecrypt(key:String, iv:String) -> String? {
        let keyArr: Array<UInt8> = key.bytes
        let ivArr: Array<UInt8> = iv.bytes
        
        let data = NSData(base64Encoded: self, options: NSData.Base64DecodingOptions.init(rawValue: 0))
                
        // byte 数组
        var encrypted: [UInt8] = []
        let count = data?.length
                
        // 把data 转成byte数组
        for i in 0..<count! {
            var temp:UInt8 = 0
            data?.getBytes(&temp, range: NSRange(location: i,length:1 ))
            encrypted.append(temp)
        }
                
        // decode AES
        var decrypted: [UInt8] = []
        do {
            decrypted = try AES(key: keyArr, blockMode: CBC(iv: ivArr), padding: .pkcs7).decrypt(encrypted)
        } catch {
        }
        
        return String(bytes: Data(decrypted), encoding: .utf8)
    }
    
}

