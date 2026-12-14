// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 Anglerson

enum MouseSensitivityTests {
    static func run(_ suite: TestSuite) {
        let larger = MouseSensitivitySupport.estimate(currentDPI: " 800 ", desiredDPI: "1200",
                                                       baseSpeed: 1.0)
        suite.expect(larger?.ratio == 1.5 && larger?.hitLimit == false,
                     "800 to 1200 has an exact ratio of 1.5")
        let atLimit = MouseSensitivitySupport.estimate(currentDPI: "400", desiredDPI: "1600",
                                                        baseSpeed: 1.0)
        suite.expect(atLimit?.speed == 3.0 && atLimit?.hitLimit == true,
                     "an estimate above the native slider range is reported as limited")
        let same = MouseSensitivitySupport.estimate(currentDPI: "800", desiredDPI: "800",
                                                     baseSpeed: 0.75)
        suite.expect(same?.speed == 0.75, "equal DPI retains the starting speed")
        suite.expect(MouseSensitivitySupport.estimate(currentDPI: "0", desiredDPI: "800",
                                                       baseSpeed: 1.0) == nil,
                     "zero DPI is not a valid divisor")
    }
}
