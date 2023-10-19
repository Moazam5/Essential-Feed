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
		session.dataTask(with: urlRequest) { _, _, _ in }.resume()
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
	 
	 func test_getFromURL_resumesDataTaskWithURL() {
		 let url = URL(string: "https://any-url.com")!
		 let task = URLSessionDataTaskSpy()
		 let session = URLSessionSpy()
		 session.stub(url: url, task: task)
		 let sut = URLSessionHTTPClient(session: session)
		 sut.get(from: url)
		 XCTAssertEqual(task.resumeCallCount, 1)
	 }
	 
	 // MARK: - Helpers
	 
	 private class URLSessionSpy: URLSession {
		 var receivedURLS = [URL]()
		 var stubs = [URL: URLSessionDataTask]()
		 
		 func stub(url: URL, task: URLSessionDataTask) {
			 stubs[url] = task
		 }
		 
		 override func dataTask(with request: URLRequest, completionHandler: @escaping (Data?, URLResponse?, Error?) -> Void) -> URLSessionDataTask {
			 receivedURLS.append(request.url!)
			 return stubs[request.url!] ?? FakeURLSessionDataTask()
		 }
	
	 }
	 
	 private class FakeURLSessionDataTask: URLSessionDataTask {
		 override func resume() {}
	 }
	 
	 private class URLSessionDataTaskSpy: URLSessionDataTask {
		 var resumeCallCount = 0
		 
		 override func resume() {
			 resumeCallCount += 1
		 }
	 }
}
