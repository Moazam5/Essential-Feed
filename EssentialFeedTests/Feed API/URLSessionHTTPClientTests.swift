//
//  URLSessionHTTPClientTests.swift
//  EssentialFeedTests
//
//  Created by Moazam Abass Mir on 10/18/23.
//

import XCTest

class URLSessionHTTPClient {
	private let session: URLSession
	
	init(session: URLSession) {
		self.session = session
	}
	
	func get(from url: URL) {
		let urlRequest = URLRequest(url: URL(string: "https://any-url.com")!)
		session.dataTask(with: urlRequest) { _, _, _ in }
	}
}

 class URLSessionHTTPClientTests: XCTestCase {

	 func test_getFromURL_createsDataTaskWithURL() {
		 let url = URL(string: "https://any-url.com")!
		 let session = URLSessionSpy()
		 let sut = URLSessionHTTPClient(session: session)
		 sut.get(from: url)
		 XCTAssertEqual(session.receivedURLS, [url])
	 }
	 
	 // MARK: - Helpers
	 
	 private class URLSessionSpy: URLSession {
		 var receivedURLS = [URL]()
		 
		 override func dataTask(with request: URLRequest, completionHandler: @escaping (Data?, URLResponse?, Error?) -> Void) -> URLSessionDataTask {
			 receivedURLS.append(request.url!)
			 return FakeURLSessionDataTask()
		 }
	
	 }
	 
	 private class FakeURLSessionDataTask: URLSessionDataTask {}
}
