//
//  SharedTestsHelpers.swift
//  EssentialFeedTests
//
//  Created by Moazam Abass Mir on 12/25/23.
//

import Foundation

func anyNSError() -> NSError {
	NSError(domain: "Any Error", code: 0)
}

func anyURL() -> URL {
	return URL(string: "https://any-url.com")!
}
