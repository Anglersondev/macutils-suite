// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 Anglerson

import CryptoKit
import Foundation
import Security

/// Who signed the code that is running, as a requirement only that same
/// signer can meet. The protected fan helper, the app that talks to it and the
/// update installer all ask "is the other side from the people who built
/// me?", and the answer has to follow the signature this build really carries
/// instead of a name written into the source.
enum CodeSigner {
    struct Identity: Equatable {
        /// A code requirement clause, ready to be joined to an identifier.
        let requirement: String
        /// True when Apple issued the certificate. Only then can Gatekeeper
        /// vouch for a download; a locally made certificate is checked by its
        /// exact fingerprint instead.
        let isAppleIssued: Bool
    }

    /// Read once: a running binary's signature does not change.
    static let current: Identity = {
        let signature = readOwnSignature()
        return identity(teamID: signature.teamID, leafSHA1: signature.leafSHA1)
    }()

    /// No certificate has this fingerprint, so nothing satisfies it. An
    /// unsigned or ad-hoc build has no signer to recognise and trusts no one.
    static let nobody = "certificate leaf = H\"0000000000000000000000000000000000000000\""

    static func identity(teamID: String?, leafSHA1: String?) -> Identity {
        if let teamID, isTeamID(teamID) {
            return Identity(
                requirement: "anchor apple generic and certificate leaf[subject.OU] = \"\(teamID)\"",
                isAppleIssued: true)
        }
        if let leafSHA1, isFingerprint(leafSHA1) {
            return Identity(requirement: "certificate leaf = H\"\(leafSHA1.lowercased())\"",
                            isAppleIssued: false)
        }
        return Identity(requirement: nobody, isAppleIssued: false)
    }

    /// The clause ends up inside a shell script and a requirement string, so
    /// only the exact shapes Apple uses are let through.
    private static let digits: ClosedRange<Unicode.Scalar> = "0"..."9"
    private static let capitals: ClosedRange<Unicode.Scalar> = "A"..."Z"
    private static let lowerHex: ClosedRange<Unicode.Scalar> = "a"..."f"
    private static let upperHex: ClosedRange<Unicode.Scalar> = "A"..."F"

    private static func isTeamID(_ value: String) -> Bool {
        value.unicodeScalars.count == 10 && value.unicodeScalars.allSatisfy {
            capitals.contains($0) || digits.contains($0)
        }
    }

    private static func isFingerprint(_ value: String) -> Bool {
        value.unicodeScalars.count == 40 && value.unicodeScalars.allSatisfy {
            digits.contains($0) || lowerHex.contains($0) || upperHex.contains($0)
        }
    }

    private static func readOwnSignature() -> (teamID: String?, leafSHA1: String?) {
        var running: SecCode?
        guard SecCodeCopySelf([], &running) == errSecSuccess, let running else { return (nil, nil) }
        var onDisk: SecStaticCode?
        guard SecCodeCopyStaticCode(running, [], &onDisk) == errSecSuccess, let onDisk else {
            return (nil, nil)
        }
        var copied: CFDictionary?
        guard SecCodeCopySigningInformation(onDisk, SecCSFlags(rawValue: kSecCSSigningInformation),
                                            &copied) == errSecSuccess,
              let info = copied as? [String: Any] else { return (nil, nil) }
        let teamID = info[kSecCodeInfoTeamIdentifier as String] as? String
        let certificates = info[kSecCodeInfoCertificates as String] as? [SecCertificate]
        let leafSHA1 = certificates?.first.map { certificate in
            Insecure.SHA1.hash(data: SecCertificateCopyData(certificate) as Data)
                .map { String(format: "%02x", $0) }.joined()
        }
        return (teamID, leafSHA1)
    }
}
