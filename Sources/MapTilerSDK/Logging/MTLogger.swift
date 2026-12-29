//
// Copyright (c) 2025, MapTiler
// All rights reserved.
// SPDX-License-Identifier: BSD 3-Clause
//
//  MTLogger.swift
//  MapTilerSDK
//

/// Protocol requirement for all Logger objects.
public protocol MTLoggable: Sendable {
    /// Logs the message with type.
    func log(_ message: String, type: MTLogType) async
}

/// Logger class used for SDK logs.
public class MTLogger {
    /// Log marker for information messages.
    public static let infoMarker: String = "MTInfo"

    /// Add a log.
    public static func log(_ message: String, type: MTLogType) {
        Task {
            await MTLoggerInternal.shared.log(message, type: type)
        }
    }

    /// Print all current logs to the console.
    public static func printLogs() {
        Task {
            await MTLoggerInternal.shared.printLogs()
        }
    }

    /// Inject a custom logger conforming to the MTLoggable protocol.
    public static func setCustomLogger(_ logger: MTLoggable) {
        Task {
            await MTLoggerInternal.shared.setCustomLogger(logger)
        }
    }
}

package actor MTLoggerInternal {
    package enum Constants {
        static let maxLogCount: Int = 8000
        static let maxCountExceededMessage: String =
        "Maximum in-memory log count exceeded, earliest logs now accessible only through OS Logs."
    }

    package static let shared: MTLoggerInternal = MTLoggerInternal()
    private var logger: MTLoggable = OSLogger()

    private init() {}

    private var logs: [MTLog] = []

    package func log(_ message: String, type: MTLogType) async {
        Task {
            // Redact before storing or forwarding, so neither printLogs nor custom loggers see secrets.
            let apiKey = await MTConfig.shared.apiKeyForRedaction
            let message = message.redactingSecrets(apiKey: apiKey)

            let log = MTLog(message: message, type: type)
            await handleLog(log)

            await logger.log(message, type: type)
        }
    }

    package func printLogs() {
        logs.forEach { log in
            print(log)
        }
    }

    package func setCustomLogger(_ logger: MTLoggable) {
        self.logger = logger
    }

    private func handleLog(_ log: MTLog) async {
        logs.append(log)

        if logs.count > Constants.maxLogCount {
            await logger.log(Constants.maxCountExceededMessage, type: .warning)

            logs.removeFirst()
        }
    }
}
