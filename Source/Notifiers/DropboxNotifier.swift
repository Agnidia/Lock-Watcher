//
//  DropboxNotifier.swift
//
//  Created on 27.08.2021.
//  Copyright © 2026 Agnidia. All rights reserved.
//

import AppKit
import CoreLocation
@preconcurrency import SwiftyDropbox

/// An additional protocol to handle Dropbox authentication completion.
protocol DropboxNotifierProtocol {
    /// Finishes OAuth with the redirect URL; returns the display name, or an empty string on failure.
    func completeDropboxAuthWith(url: URL) async -> String
}

/// A service responsible for handling and sending image notifications to Dropbox.
///
/// Uploads use the client read at `init` or after a completed OAuth redirect.
///
/// - Note: Not declared `Sendable`. The OAuth completion writes `client`, and `send(_:)` reads it,
///   without synchronisation.
final class DropboxNotifier: NotifierProtocol, DropboxNotifierProtocol {
    // MARK: - Dependency injection
    
    private let logger: LogProtocol
    
    // MARK: - Variables
    
    /// A client to interact with the Dropbox API.
    /// - Note: Thread-safe per SwiftyDropbox SDK documentation.
    private var client: DropboxClient?
    
    // MARK: - Initializer
    
    init(logger: LogProtocol = Log(category: .dropboxNotifier)) {
        self.logger = logger
        client = DropboxClientsManager.authorizedClient
    }
    
    // MARK: - Public methods
    
    /// Configures the Dropbox SDK with the app key. Call once per process and before `authorize(on:)`,
    /// because the SDK traps on a second setup.
    ///
    /// - Parameter settings: Unused.
    func register(with settings: AppSettingsProtocol) {
        DropboxClientsManager.setupWithAppKeyDesktop(Secrets.dropboxKey)
    }
    
    /// Uploads the movie of a video record, then the still annotated with the record's details.
    ///
    /// - Throws: `NotifierError` when there is no file, client or image data, or the upload fails.
    func send(_ thiefDto: ThiefDto) async throws {
        guard let media = thiefDto.media else {
            logger.error("wrong file path")
            throw NotifierError.invalidFilePath
        }
        
        guard let client else {
            throw NotifierError.authenticationRequired
        }
        
        logger.debug("send: \(thiefDto)")
        
        if case .video(let movie, _) = media {
            try await upload(path: "/\(movie.lastPathComponent)") { client.files.upload(path: $0, input: movie) }
        }
        
        guard let filePath = thiefDto.filePath else {
            return
        }
        
        var image = NSImage(contentsOf: filePath)
        let info = thiefDto.description()
        if !info.isEmpty {
            image = image?.imageWithText(text: info)
        }
        
        guard let data = image?.jpegData(quality: thiefDto.compressionFactor), !data.isEmpty else {
            throw NotifierError.emptyData
        }
        
        try await upload(path: "/\(filePath.lastPathComponent)") { client.files.upload(path: $0, input: data) }
    }
    
    private func upload(path: String, request: (String) -> UploadRequest<Files.FileMetadataSerializer, Files.UploadErrorSerializer>) async throws {
        try await withCheckedThrowingContinuation { (continuation: CheckedContinuation<Void, Error>) in
            request(path)
                .response { [weak self] response, error in
                    if let response {
                        self?.logger.debug("\(response)")
                        continuation.resume()
                    } else if let error {
                        self?.logger.error("\(error)")
                        continuation.resume(throwing: NotifierError.uploadFailed(error as Error))
                    } else {
                        continuation.resume()
                    }
                }
                .progress { [weak self] progressData in
                    self?.logger.debug("progress: \(progressData)")
                }
        }
    }
    
    /// Initiates the Dropbox authentication flow.
    ///
    /// - Parameter controller: The view controller from which the authentication flow is started.
    @MainActor
    static func authorize(on controller: NSViewController) {
        let scopeRequest = ScopeRequest(scopeType: .user, scopes: ["account_info.read", "files.content.write"], includeGrantedScopes: false)
        DropboxClientsManager.authorizeFromControllerV2(sharedApplication: NSApplication.shared,
                                                        controller: controller,
                                                        loadingStatusDelegate: nil,
                                                        openURL: { url in NSWorkspace.shared.open(url) },
                                                        scopeRequest: scopeRequest)
    }
    
    /// Unlinks the SDK's clients. An existing instance keeps the client it already holds.
    static func logout() {
        DropboxClientsManager.unlinkClients()
    }
    
    /// Handles the Dropbox authentication completion by using the provided URL.
    ///
    /// - Parameter url: The URL returned after completing the authentication flow.
    /// - Returns: The display name of the authenticated user, or empty string on failure.
    func completeDropboxAuthWith(url: URL) async -> String {
        await MainActor.run {
            NSApp.activate(ignoringOtherApps: true)
        }
        
        return await withCheckedContinuation { continuation in
            DropboxClientsManager.handleRedirectURL(url, includeBackgroundClient: false) { [weak self] authResult in
                switch authResult {
                case .success:
                    self?.client = DropboxClientsManager.authorizedClient
                    let currentAccount = self?.client?.users.getCurrentAccount()
                    currentAccount?.response { user, _ in
                        let displayName = user?.name.displayName ?? ""
                        continuation.resume(returning: displayName)
                    }
                case .cancel, .error:
                    continuation.resume(returning: "")
                case .none:
                    continuation.resume(returning: "")
                }
            }
        }
    }
}
