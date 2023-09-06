//
//  RemoteFeedLoader.swift
//  EssentialFeed
//
//  Created by Moazam Abass Mir on 9/6/23.
//

import Foundation

public protocol HTTPClient {
	func get(from url: URL)
}

public final class RemoteFeedLoader {
	let url: URL
	let client: HTTPClient
	 
	public init(url: URL, client: HTTPClient) {
		self.url = url
		self.client = client
	}
	
	public func load() {
		client.get(from: self.url)
	}
}


