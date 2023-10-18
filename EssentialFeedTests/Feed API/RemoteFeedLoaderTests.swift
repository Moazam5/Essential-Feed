//
//  RemoteFeedLoaderTests.swift
//  EssentialFeedTests
//
//  Created by Moazam Abass Mir on 9/3/23.
//

import XCTest
import EssentialFeed


final class RemoteFeedLoaderTests: XCTestCase {
	
	func test_init_doesNotRequestDataFromURL() {
		let (_, client) = self.makeSUT()
		
		XCTAssertTrue(client.requestedURLs.isEmpty)
	}
	
	func test_load_requestsDataFromURL() {
		// Arrange
		let url =  URL(string:"https://a-given-url.com")!
		let (sut, client) = makeSUT(from: url)
		
		// Act
		sut.load { _ in }
		
		// Assert
		XCTAssertEqual([url], client.requestedURLs)
	}
	
	func test_loadTwice_requestsDataFromURLTwice() {
		let url =  URL(string:"https://a-given-url.com")!
		let (sut, client) = makeSUT(from: url)
		
		sut.load { _ in }
		sut.load { _ in }
		XCTAssertEqual(client.requestedURLs, [url, url])
	}
	
	func test_load_deliversErrorOnClientError() {
		// Arrange
		let (sut, client) = self.makeSUT()
		
		self.expect(sut, toCompleteWith: self.failure(.connectivity )) {
			let clientError = NSError(domain: "Test", code: 0)
			client.complete(with: clientError)
		}
	}
	
	func test_load_deliversErrorOnNon200HTTPResponse() {
		// Arrange Given
		let (sut, client) = self.makeSUT()
		
		// Act When
		let statusCodes = [199, 201, 300, 400, 500]
		// Assert Then
		for (index, statusCode) in statusCodes.enumerated() {
			self.expect(sut, toCompleteWith: self.failure(.invalidData)) {
				let json = makeItemsJSON([])
				client.complete(withStatusCode: statusCode, data: json, at: index)
				
			}
		}
	}
	
	func test_load_deliversErrorOn200HTTPResponseWithInvalidJSON() {
		let (sut, client) = self.makeSUT()
		
		self.expect(sut, toCompleteWith: self.failure(.invalidData)) {
			let invalidJSON = Data("Invalid JSON".utf8)
			client.complete(withStatusCode: 200, data: invalidJSON)
		}
	}
	
	func test_load_deliversNoItemsOn200HTTPResponseWithEmptyJSONList() {
		let (sut, client) = self.makeSUT()
		
		self.expect(sut, toCompleteWith: .success([])) {
			let emptyListJSON = Data("{\"items\": []}".utf8)
			client.complete(withStatusCode: 200, data: emptyListJSON)
		}
	}
	
	func test_load_deliversItemsOn200HTTPResponseWithJSONItems() {
		let (sut, client) = self.makeSUT()
		
		let item1 = makeItem(id: UUID(),
							 imageURL: URL(string: "https://a-url.com")!)
		
		let item2 = makeItem(id: UUID(),
							 description: "a description",
							 location: "a location",
							 imageURL: URL(string: "https://another-url.com")!)
		
		let items = [item1.model, item2.model]
		
		self.expect(sut, toCompleteWith: .success(items)) {
			let json = self.makeItemsJSON([item1.json, item2.json])
			client.complete(withStatusCode: 200, data: json)
		}
	}
	
	func test_load_doesNotDeliverResultAfterSUTInstanceHasBeenDeallocated() {
		let url = URL(string:"https://a-given-url.com")!
		let client = HTTPClientSpy()
		var sut: RemoteFeedLoader? = RemoteFeedLoader(url: url, client: client)
		
		var capturedResults = [RemoteFeedLoader.Result]()
		sut?.load(completion: { capturedResults.append($0) })
		
		sut = nil
		client.complete(withStatusCode: 200, data: makeItemsJSON([]))
		
		XCTAssertTrue(capturedResults.isEmpty)
	}
	
	// MARK: - Helpers
	func makeSUT(from url: URL = URL(string:"https://a-given-url.com")!, file: StaticString = #file, line: UInt = #line) -> (sut: RemoteFeedLoader, client: HTTPClientSpy) {
		let client = HTTPClientSpy()
		let sut = RemoteFeedLoader(url: url, client: client)
		trackForMemoryLeaks(sut, file: file, line: line)
		trackForMemoryLeaks(client, file: file, line: line)
		return (sut, client)
	}
	
	private func trackForMemoryLeaks(_ instance: AnyObject, file: StaticString = #file, line: UInt = #line) {
		addTeardownBlock { [weak instance] in
			XCTAssertNil(instance, "Instance should be deallocated, potential memory leak.", file: file, line: line)
		}
	}
	
	private func makeItem(id: UUID, description: String? = nil, location: String? = nil, imageURL: URL) -> (model: FeedItem, json: [String: Any]) {
		let item = FeedItem(id: id, description: description, location: location, imageURL: imageURL)
		let json = [
			"id": item.id.uuidString,
			"description": item.description,
			"location": item.location,
			"image": item.imageURL.absoluteString
		].compactMapValues({ $0 })
		return (item, json)
	}
	
	private func makeItemsJSON(_ items: [[String: Any]]) -> Data {
		let json = ["items": items]
		return try! JSONSerialization.data(withJSONObject: json)
	}
	
	private func expect(_ sut: RemoteFeedLoader, toCompleteWith expectedResult: RemoteFeedLoader.Result, when action: () -> Void, file: StaticString = #file, line: UInt = #line) {
		
		let exp = expectation(description: "Wait for load completion")

		sut.load(completion: { receivedResult in
			switch (receivedResult, expectedResult) {
				case let (.success(expectedResult), .success(receivedResult)):
					XCTAssertEqual(expectedResult, receivedResult, file: file, line: line)
				case let (.failure(expectedError as RemoteFeedLoader.Error), .failure(receivedError as RemoteFeedLoader.Error )):
					XCTAssertEqual(expectedError, receivedError, file: file, line: line)
				default:
					XCTFail("Expected result \(expectedResult) got \(receivedResult) instead", file: file, line: line)
			}
			exp.fulfill()
		})
		
		action()
		wait(for: [exp], timeout: 1.0)
	}
	
	private func failure(_ error: RemoteFeedLoader.Error) -> RemoteFeedLoader.Result {
		return .failure(error)
	}
	
	class HTTPClientSpy: HTTPClient {
		var messages = [(url: URL, completion: (HTTPClientResult) -> Void)]()
		
		var requestedURLs: [URL] {
			return self.messages.map { $0.url }
		}
		
		func get(from url: URL, completion: @escaping (HTTPClientResult) -> Void) {
			self.messages.append((url, completion))
		}
		
		func complete(with error: Error, at index: Int = 0) {
			self.messages[index].completion(.failure(error))
		}
		
		func complete(withStatusCode code: Int, data: Data, at index: Int = 0) {
			let url = self.requestedURLs[index]
			let httpResponse = HTTPURLResponse(url: url, statusCode: code, httpVersion: nil, headerFields: nil)!
			self.messages[index].completion(.success(data, httpResponse))
		}
	}
	
}
