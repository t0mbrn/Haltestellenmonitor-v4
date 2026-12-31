//
//  AdaptiveStack.swift
//  Haltestellenmonitor1-DD
//

import SwiftUI

/// Places its content side by side, or stacked at accessibility text sizes.
struct AdaptiveStack<Content: View>: View {
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize
    @ViewBuilder var content: Content

    var body: some View {
        let layout = dynamicTypeSize.isAccessibilitySize
            ? AnyLayout(VStackLayout(alignment: .leading))
            : AnyLayout(HStackLayout())
        layout { content }
    }
}
