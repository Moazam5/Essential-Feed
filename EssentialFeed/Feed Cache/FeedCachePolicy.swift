//
//  FeedCachePolicy.swift
//  EssentialFeed
//
//  Created by Moazam Abass Mir on 12/25/23.
//

import Foundation

internal final class FeedCachePolicy {
	private init() {}
	
	private static let calendar = Calendar(identifier: .gregorian)
	
	private static var maxCacheInDays: Int {
		return 7
	}
	
	internal static func validate(_ timestamp: Date, against date: Date) -> Bool {
		guard let maxCacheAge = calendar.date(byAdding: .day, value: self.maxCacheInDays, to: timestamp) else {
			return false
		}
		
		return date < maxCacheAge
	}
}
