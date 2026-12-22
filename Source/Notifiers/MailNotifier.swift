//
//  MailNotifier.swift
//
//  Created on 28.03.2021.
//  Copyright © 2026 Agnidia. All rights reserved.
//

import CoreLocation
import Foundation

/// Sends a record through the Mail app's default account, by way of the XPCMail service.
///
/// `@unchecked Sendable`: XPC connections are thread-safe, and the settings reference is set once in `register(with:)`
/// and only read after that.
final class MailNotifier: NotifierProtocol, @unchecked Sendable {
    // MARK: - Dependency injection
    
    private let logger: LogProtocol
    
    // MARK: - Variables
    
    /// The application settings used to configure the mail notifier.
    /// - Note: Set once during `register()` and only read thereafter.
    private nonisolated(unsafe) var settings: AppSettingsProtocol!
    
    private let kServiceName = "com.igrsoft.XPCMail"
    
    /// An XPC connection responsible for interprocess communication with the XPCMail service.
    /// - Note: XPC connections are inherently thread-safe.
    private lazy var connection: NSXPCConnection = {
        let connection = NSXPCConnection(serviceName: kServiceName)
        connection.remoteObjectInterface = NSXPCInterface(with: XPCMailProtocol.self)
        connection.resume()
        
        connection.interruptionHandler = { [weak self] in
            self?.logger.error("XPCMail interrupted")
        }
        connection.invalidationHandler = { [weak self] in
            self?.logger.error("XPCMail invalidated")
        }
        
        return connection
    }()
    
    /// The remote service object that allows for communication with the XPCMail service.
    /// - Note: XPC proxies are thread-safe.
    private lazy var service: XPCMailProtocol = {
        connection.remoteObjectProxyWithErrorHandler { [weak self] error in
            self?.logger.error("Received error: \(error.localizedDescription)")
        } as! XPCMailProtocol
    }()
    
    // MARK: - Initializer
    
    init(logger: LogProtocol = Log(category: .mailNotifier)) {
        self.logger = logger
    }
    
    // MARK: - Public methods
    
    /// Must run before `send(_:)`, which force-unwraps the stored settings.
    ///
    /// - Parameter settings: The application settings to configure the mail notifier.
    func register(with settings: AppSettingsProtocol) {
        self.settings = settings
    }
    
    /// Sends a mail notification based on the provided `ThiefDto` information.
    ///
    /// This function communicates with the XPCMail service to dispatch the mail; a movie over the size limit is replaced by the still.
    ///
    /// - Parameter thiefDto: The data object containing the details to be included in the mail.
    /// - Throws: `NotifierError` when the record has no file or no recipient is set. The XPC call has no
    ///   reply, so a failure to send is not reported.
    func send(_ thiefDto: ThiefDto) async throws {
        guard let media = thiefDto.media,
              let filePath = MediaAttachmentPolicy.attachment(for: media, limitBytes: MediaAttachmentPolicy.mailLimitBytes, logger: logger)?.path
        else {
            logger.error("wrong file path")
            throw NotifierError.invalidFilePath
        }
        
        let mail = settings.sync.mailRecipient
        guard !mail.isEmpty else {
            logger.error("missed mail address")
            throw NotifierError.missingConfiguration("mailRecipient")
        }
        
        logger.debug("send: \(thiefDto)")
        
        // XPC service is fire-and-forget, no async response needed
        service.sendMail(mail, coordinates: thiefDto.coordinate ?? kCLLocationCoordinate2DInvalid, attachment: filePath)
    }
}
