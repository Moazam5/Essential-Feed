//
//  URLSessionHTTPClient.swift
//  EssentialFeed
//
//  Created by Moazam Abass Mir on 10/22/23.
//

import Foundation

public class URLSessionHTTPClient: HTTPClient {
	private let session: URLSession
	
	public init(session: URLSession = .shared) {
		self.session = session
	}
	
	private struct UnexpectedValuesRepresentation: Error {}
	
	public func get(from url: URL, completion: @escaping (HTTPClientResult) -> Void) {
		let urlRequest = URLRequest(url: URL(string: "https://any-url.com")!)
		session.dataTask(with: urlRequest) { data, response, error in
			if let error {
				completion(.failure(error))
			} else if let data = data, let response = response as? HTTPURLResponse {
				completion(.success(data, response ))
			} else {
				completion(.failure(UnexpectedValuesRepresentation()))
			}
		}
		.resume()
	}
}
