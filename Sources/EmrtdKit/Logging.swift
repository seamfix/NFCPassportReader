//
//  Logging.swift
//  EmrtdKit
//

import Foundation
import OSLog

/// Controls the library's protocol tracing.
///
/// Off by default. The debug and info traces carry BAC and PACE key material, MRZ derived
/// hashes, the assembled MRZ key and raw chip responses — none of which belongs in a device
/// log. Enable it only while debugging, and never in a shipping build.
///
/// Errors and warnings are always emitted; they carry no document data.
public enum EmrtdLogging {
    public static var isEnabled: Bool = false
}

struct CategoryLogger {
    private let logger: os.Logger

    init(subsystem: String, category: String) {
        logger = os.Logger(subsystem: subsystem, category: category)
    }

    // @autoclosure so the interpolation is never evaluated while tracing is off: several
    // call sites hex encode whole APDUs, which is not work to do for a discarded string.
    func debug(_ message: @autoclosure () -> String) {
        guard EmrtdLogging.isEnabled else { return }
        let text = message()
        logger.debug("\(text)")
    }

    func info(_ message: @autoclosure () -> String) {
        guard EmrtdLogging.isEnabled else { return }
        let text = message()
        logger.info("\(text)")
    }

    func warning(_ message: @autoclosure () -> String) {
        let text = message()
        logger.warning("\(text)")
    }

    func error(_ message: @autoclosure () -> String) {
        let text = message()
        logger.error("\(text)")
    }
}

// Deliberately shadows os.Logger within this module so the 217 existing call sites compile
// unchanged. Confining the change to this file keeps future upstream merges cheap.
enum Logger {
    // Upstream force unwrapped this, which traps in bundles without an identifier.
    private static let subsystem = Bundle.main.bundleIdentifier ?? "com.seamfix.emrtdkit"

    static let passportReader = CategoryLogger(subsystem: subsystem, category: "passportReader")
    static let tagReader = CategoryLogger(subsystem: subsystem, category: "tagReader")
    static let secureMessaging = CategoryLogger(subsystem: subsystem, category: "secureMessaging")
    static let openSSL = CategoryLogger(subsystem: subsystem, category: "openSSL")
    static let bac = CategoryLogger(subsystem: subsystem, category: "BAC")
    static let chipAuth = CategoryLogger(subsystem: subsystem, category: "chipAuthentication")
    static let pace = CategoryLogger(subsystem: subsystem, category: "PACE")
}
