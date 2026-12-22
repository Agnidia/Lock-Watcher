//
//  NetworkUtil.swift
//
//  Created on 03.01.2022.
//  Copyright © 2026 Agnidia. All rights reserved.
//

import Foundation
import SimpleTracer

/// `NetworkUtilProtocol` provides an interface for networking utilities such as fetching IP addresses and performing trace routes.
protocol NetworkUtilProtocol {
    /// Fetches the device's public IP address from an external service.
    /// - Returns: The response body without validation, or an empty string when the request fails.
    nonisolated(nonsending) func getIFAddresses() async -> String
    
    /// Executes a trace route to the specified host. Call on the main thread, whose run loop drives it.
    ///
    /// `complete` may never run, because a newer call stops the pending trace and reaching the hop limit
    /// ends a trace silently. It may also run more than once after send failures.
    ///
    /// - Parameters:
    ///   - host: The IP or domain address to trace.
    ///   - complete: Receives the trace as text.
    func getTraceRoute(host: String, complete: @escaping Commons.StringClosure)
}

/// `NetworkUtil` provides utilities for network-related tasks, such as fetching the device's IP address and performing trace routes.
public final class NetworkUtil: NetworkUtilProtocol {
    // MARK: - Dependency injection
    
    private var logger: LogProtocol
    
    // MARK: - Variables
    
    private var simpleTracer: SimpleTracer?
    
    // MARK: - Initialiser
    
    init(logger: LogProtocol = Log(category: .networkUtil)) {
        self.logger = logger
    }
    
    deinit {
        simpleTracer?.stop()
    }
    
    // MARK: - Public methods
    
    /// Fetch the device's public IP address from ipify.org.
    ///
    /// - Returns: The public IP address or an empty string if fetching fails.
    nonisolated(nonsending) func getIFAddresses() async -> String {
        guard let url = URL(string: "https://api.ipify.org") else {
            logger.error("Network Error: Invalid URL")
            return ""
        }
        
        do {
            let (data, _) = try await URLSession.shared.data(from: url)
            return String(decoding: data, as: UTF8.self).trimmingCharacters(in: .whitespacesAndNewlines)
        } catch {
            logger.error("Network Error: \(error.localizedDescription)")
            return ""
        }
    }
    
    /// Executes a trace route to the specified host and returns the result.
    ///
    /// - Parameters:
    ///   - host: The IP or domain address to trace.
    ///   - complete: A closure executed upon completion of the trace, returning the trace's result as a string.
    func getTraceRoute(host: String, complete: @escaping Commons.StringClosure) {
        var traceRoute = ""
        
        // SimpleTracer keeps no shared instance, so the tracer lives only as long as this reference.
        simpleTracer?.stop()
        simpleTracer = SimpleTracer(host: host, maxTraceTTL: 16) { result in
            switch result {
            case .finished(_, let ip, _):
                traceRoute += "\(ip)}"
                complete(traceRoute)
            case .failed(let error):
                traceRoute += "\(error)}"
                complete(traceRoute)
            case .start(_, let ip, _):
                traceRoute += "Trace route: { \(ip)\n"
            case .router(_, let ip, _):
                traceRoute += "- \(ip)\n"
            case .routerDoesNotRespond:
                traceRoute += "- * * *\n"
            }
        }
        simpleTracer?.start()
    }
}
