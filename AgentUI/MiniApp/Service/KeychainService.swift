//
//  KeychainService.swift
//  AgentUI
//
//  Created by Claude on 2026/01/22.
//

import Foundation

struct TokenData {
    let accessToken: String
    let refreshToken: String
}

struct User {
    let id: String
    let avatar: String
    let nickName: String
    let displayName: String
}

class KeychainService {
    static let shared = KeychainService()

    private init() {}

    func getTokenData() throws -> TokenData {
        // Placeholder implementation - returns default tokens
        return TokenData(
            accessToken: "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpZCI6Ijc3MzEwZGU1NDIwYTQ5MWM5NjcxZDA0NWIyNGFmY2FiIiwiZW1haWwiOiJqYW1zLndvcmsuYmdAZ21haWwuY29tIiwiZW5kcG9pbnRAODlfSUQiOiJiODYyNzkxNjlhMTA0NTNmYTE3NjI4ODdlNTUzYTRkMCIsInBsYXQiOjAsImV4cCI6MTc2ODYwMDA3MiwiaWF0IjoxNzY4NTEzNjcyfQ.eGBAjTSXh4yWV6Vs7nD5wBLvR1MuV-NbmcQB2cmPdWo",
            refreshToken: "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJyX2lkIjoiNzczMTBkZTU0MjBhNDkxYzk2NzFkMDQ1YjI0YWZjYWIiLCJyX2VtYWlsIjoiamFtcy53b3JrLmJnQGdtYWlsLmNvbSIsImVuZHBvaW50QDI5X0lEIjoiYjg2Mjc5MTY5YTEwNDUzZmExNzYyODg3ZTU1M2E0ZDAiLCJwbGF0IjowLCJleHAiOjE3Njg2ODY0NzIsImlhdCI6MTc2ODUxMzY3Mn0.PTlbFcTHs1JwHorxHQTH7XfT46OfN08_0pc93yUps4o"
        )
    }

    func getUser() throws -> User {
        // Placeholder implementation - returns default user
        return User(
            id: "default_user",
            avatar: "",
            nickName: "User",
            displayName: "User"
        )
    }
}
