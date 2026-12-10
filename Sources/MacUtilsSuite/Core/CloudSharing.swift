// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 Anglerson

import Foundation

/// Expiring share links and in-app feedback need a server this build does not run.
/// While false, every upload path refuses before touching the network and the
/// settings that configure it stay hidden.
enum CloudSharing {
    #if CLOUD_SHARING_TESTS
    /// The test target keeps exercising the upload paths, which stay in the
    /// code for whoever runs a server of their own.
    static let isAvailable = true
    #else
    static let isAvailable = false
    #endif
    static let issuesURL = URL(string: "https://github.com/Anglersondev/macutils-suite/issues/new")!
}
