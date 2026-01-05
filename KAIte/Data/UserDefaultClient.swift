//
//  UserDefaultClient.swift
//  KAIte
//
//  Created by 松下和也 on 2026/01/04.
//

import Dependencies
import Foundation

enum UserDefaultClientKey: DependencyKey {
    static var liveValue: UserDefaultClientProtocol = UserDefaultClient()
}

protocol UserDefaultClientProtocol: Sendable {
    var isSimulator: Bool { get set }
    var nativeLanguage: String? { get set }
}

struct UserDefaultClient: UserDefaultClientProtocol {
    enum Key: String {
        case isSimulator
        case nativeLanguage
    }
    
    var isSimulator: Bool {
        get {
            get(.isSimulator) ?? false
        }
        
        set{
            set(newValue, forKey:.isSimulator)
        }
    }
    
    var nativeLanguage: String? {
        get {
            get(.nativeLanguage)
        }
        
        set{
            set(newValue, forKey: .nativeLanguage)
        }
    }
    
    private func get<T>(_ key: Key, as type: T.Type = T.self) -> T? {
        return UserDefaults.standard.object(forKey: key.rawValue) as? T
    }
    
    private func set<T>(_ value: T?, forKey key: Key) {
        if let value = value {
            UserDefaults.standard.set(value, forKey: key.rawValue)
        } else {
            UserDefaults.standard.removeObject(forKey: key.rawValue)
        }
    }
    
}
