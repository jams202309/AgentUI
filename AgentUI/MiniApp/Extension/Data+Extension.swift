//
//  Data+Extension.swift
//  FileEditor
//
//  Created by Ran Jun on 2022/9/4.
//

import Foundation
import CommonCrypto

extension Data {
    var toMd5: String {
        var digest = [UInt8](repeating: 0, count: Int(CC_SHA256_DIGEST_LENGTH))
        _ = withUnsafeBytes {
            CC_SHA256($0.baseAddress, UInt32(count), &digest)
        }
        return digest.map { String(format:"%02x", UInt8($0)) }.joined()
    }
    var toBase64: String {
        return  self.base64EncodedString(options: Data.Base64EncodingOptions.lineLength64Characters)
    }
}
