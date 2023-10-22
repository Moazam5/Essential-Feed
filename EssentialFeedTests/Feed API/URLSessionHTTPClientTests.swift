//
//  URLSessionHTTPClientTests.swift
//  EssentialFeedTests
//
//  Created by Moazam Abass Mir on 10/18/23.
//

import XCTest
import EssentialFeed

class URLSessionHTTPClient {
	private let session: URLSession
	
	init(session: URLSession = .shared) {
		self.session = session
	}
	
	struct UnexpectedValuesRepresentation: Error {}
	
	func get(from url: URL, completion: @escaping (HTTPClientResult) -> Void) {
		let urlRequest = URLRequest(url: URL(string: "https://any-url.com")!)
		session.dataTask(with: urlRequest) { _, _, error in
			if let error {
				completion(.failure(error))
			} else {
				completion(.failure(UnexpectedValuesRepresentation()))
			}
		}
		.resume()
	}
}

 class URLSessionHTTPClientTests: XCTestCase {
	 
	 override class func setUp() {
		 super.setUp()
		 
		 URLProtocolStub.startInterceptingRequests()
	 }
	 
	 override class func tearDown() {
		 super.tearDown()
		 URLProtocolStub.stopInterceptingRequests()
	 }
	 
	 func test_getFromURL_performsGETRequestWithURL() {
		 // Arrange
		 let url = self.anyURL()
		 let exp = expectation(description: "Wait for request")
		 
		 // Act

		 URLProtocolStub.observeRequests { request in
			 // Assert
			 XCTAssertEqual(request.url, url)
			 XCTAssertEqual(request.httpMethod, "GET")
			 exp.fulfill()
		 }
		 makeSUT().get(from: url) { _ in }
 
		 
		 wait(for: [exp], timeout: 1.0)
	 }
	 
	 func test_getFromURL_failsOnRequestError() {
		 let url = self.anyURL()
		 let error = NSError(domain: "Any Domain", code: 1)

		 URLProtocolStub.stub(url: url, data: nil, response: nil, error: error)
		 
		 let exp = expectation(description: "wait for completion")
		 makeSUT().get(from: url) { result in
			 switch result {
				 case .failure(let receivedError as NSError):
					 // This was added to fix a bug when comparing just the error.
					 XCTAssertEqual(receivedError.domain, error.domain)
				 default:
					 XCTFail("Expected failure with error \(error) , got \(result) instead")
			 }
			 
			 exp.fulfill()
		 }
		 wait(for: [exp], timeout: 1.0)
	 }
	 
	 func test_getFromURL_failsOnAllNilValues() {
		 let url = self.anyURL()
		 URLProtocolStub.stub(url: url, data: nil, response: nil, error: nil)
		 
		 let exp = expectation(description: "wait for completion")
		 makeSUT().get(from: url) { result in
			 switch result {
				 case .failure:
					 break
				 default:
					 XCTFail("Expected failure \(result) instead")
			 }
			 
			 exp.fulfill()
		 }
		 wait(for: [exp], timeout: 1.0)
	 }
	 
	 
	 // MARK: - Helpers
	 
	 private func makeSUT(file: StaticString = #file, line: UInt = #line) -> URLSessionHTTPClient {
		 let sut = URLSessionHTTPClient()
		 trackForMemoryLeaks(sut, file: file, line: line)
		 return sut
	 }
	 
	 private func anyURL() -> URL {
		 return URL(string: "https://any-url.com")!
	 }
	 
	 private class URLProtocolStub: URLProtocol {
		 private static var stub: Stub?
		 private static var requestObserver: ((URLRequest) -> Void)?
		 
		 private struct Stub {
			 let data: Data?
			 let response: URLResponse?
			 let error: Error?
		 }
		 
		 static func stub(url: URL, data: Data?, response: URLResponse?,  error: Error?) {
			 stub = Stub(data: data, response: response, error: error)
		 }
		 
		 static func observeRequests(observer: @escaping (URLRequest) -> Void) {
			 self.requestObserver = observer
		 }
		 
		 static func startInterceptingRequests() {
			 URLProtocol.registerClass(URLProtocolStub.self)
		 }
		 
		 static func stopInterceptingRequests() {
			 URLProtocol.unregisterClass(URLProtocolStub.self)
			 stub = nil
			 requestObserver = nil
		 }
		 
		 override class func canInit(with request: URLRequest) -> Bool {
			 self.requestObserver?(request)
			 return true
		 }
		 
		 override class func canonicalRequest(for request: URLRequest) -> URLRequest {
			 return request
		 }
		 
		 override func startLoading() {
			 if let data = URLProtocolStub.stub?.data {
				 self.client?.urlProtocol(self, didLoad: data)
			 }
			 
			 if let response = URLProtocolStub.stub?.response {
				 self.client?.urlProtocol(self, didReceive: response, cacheStoragePolicy: .notAllowed)
			 }
			 
			 if let error = URLProtocolStub.stub?.error {
				 self.client?.urlProtocol(self, didFailWithError: error)
			 }
			 self.client?.urlProtocolDidFinishLoading(self)
		 }
		 
		 override func stopLoading() {}
	 }
}
