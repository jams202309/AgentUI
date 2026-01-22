//
//  BaseResult.swift
//  FileEditor
//
//  Created by Ran Jun on 2022/9/4.
//

import Foundation

public enum BaseResult<S, F> {
    case success(S)
    case failure(F)
}
