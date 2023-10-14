//
//  RemoteFeedLoader.swift
//  EssentialFeed
//
//  Created by Moazam Abass Mir on 9/6/23.
//

import Foundation

public enum HTTPClientResult {
	case success(Data, HTTPURLResponse)
	case failure(Error)
}

public protocol HTTPClient {
	func get(from url: URL, completion: @escaping (HTTPClientResult) -> Void)
}

public final class RemoteFeedLoader {
	let url: URL
	let client: HTTPClient
	
	public enum Error: Swift.Error {
		case connectivity
		case invalidData
	}
	
	public enum Result: Equatable {
		case success([FeedItem])
		case failure(Error)
	}
	
	public init(url: URL, client: HTTPClient) {
		self.url = url
		self.client = client
	}
	
	public func load(completion: @escaping (Result) -> Void) {
		client.get(from: self.url, completion: { result in
			switch result {
				case let .success(data, response):
					do {
						let items = try FeedItemMapper.map(data, response: response)
						completion(.success(items))
					} catch {
						completion(.failure(.invalidData))
					}
				case .failure:
					completion(.failure(.connectivity))
			}
		})
	}
}

private struct FeedItemMapper {
	private struct Root: Decodable {
		let items: [Item]
	}

	// Model for API
	private struct Item: Decodable {
		let id: UUID
		let description: String?
		let location: String?
		let image: URL
		
		var feedItem: FeedItem {
			return FeedItem(id: id,
							description: description,
							location: location,
							imageURL: image)
		}
	}

	static func map(_ data: Data, response: HTTPURLResponse) throws -> [FeedItem] {
		guard response.statusCode == 200 else {
			throw RemoteFeedLoader.Error.invalidData
		}
		return try JSONDecoder().decode(Root.self, from: data).items.map({ $0.feedItem })
	}
}
