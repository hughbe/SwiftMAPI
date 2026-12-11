//
//  RestrictionNesting.swift
//
//
//  Restrictions nest: an AND of NOTs of ORs, or a restriction-typed property value inside a
//  restriction. Parsing recurses, so a crafted restriction nested a million deep would overflow the
//  stack. Real restrictions nest a few levels, so parsing stops at a fixed depth instead.
//

import Foundation

internal enum RestrictionNesting {
    /// The most restrictions that can be open at once on one thread.
    static let limit = 100

    private static let key = "MAPI.RestrictionNesting.depth"

    /// Call on entering a restriction's parser, with `defer { RestrictionNesting.leave() }`.
    static func enter() throws {
        let dictionary = Thread.current.threadDictionary
        let depth = (dictionary[key] as? Int ?? 0) + 1
        guard depth <= limit else {
            throw MAPIError.corrupted
        }

        dictionary[key] = depth
    }

    static func leave() {
        let dictionary = Thread.current.threadDictionary
        dictionary[key] = (dictionary[key] as? Int ?? 1) - 1
    }
}
