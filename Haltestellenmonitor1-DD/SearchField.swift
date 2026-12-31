import SwiftUI

struct SearchField: ViewModifier {
    @Binding var text: String
    let focusOnAppear: Bool
    @State private var isPresented: Bool
    @State private var isScrolled = false
    @FocusState private var isFocused: Bool

    init(text: Binding<String>, focusOnAppear: Bool = false) {
        _text = text
        self.focusOnAppear = focusOnAppear
        _isPresented = State(initialValue: focusOnAppear)
    }

    func body(content: Content) -> some View {
        // The system's bottom search field ends up behind the tab bar
        if #available(iOS 26, *), UIDevice.current.userInterfaceIdiom == .phone {
            content
                .scrollDismissesKeyboard(.immediately)
                .safeAreaBar(edge: .bottom) {
                    let isHidden = isScrolled && text.isEmpty && !isFocused
                    field
                        .opacity(isHidden ? 0 : 1)
                        .offset(y: isHidden ? 40 : 0)
                        .animation(.smooth, value: isHidden)
                }
                // the tab bar also only comes back at the top
                .onScrollGeometryChange(for: Bool.self) {
                    $0.contentOffset.y + $0.contentInsets.top > 20
                } action: { _, isScrolled in
                    self.isScrolled = isScrolled
                }
                .onAppear {
                    if focusOnAppear { isFocused = true }
                }
        } else {
            content.searchable(
                text: $text,
                isPresented: $isPresented,
                placement: .navigationBarDrawer(displayMode: .always)
            )
        }
    }

    @available(iOS 26, *)
    private var field: some View {
        HStack {
            Image(systemName: "magnifyingglass")
                .accessibilityHidden(true)
            TextField("Suchen", text: $text, prompt: Text("Suchen").foregroundStyle(Color.primary.opacity(0.6)))
                .focused($isFocused)
                .autocorrectionDisabled()
                .submitLabel(.search)
            if !text.isEmpty {
                Button {
                    text = ""
                } label: {
                    Label("Suche löschen", systemImage: "xmark.circle.fill")
                        .labelStyle(.iconOnly)
                        .foregroundStyle(.secondary)
                }
            }
        }
        .padding(.horizontal)
        .frame(minHeight: 48)
        .contentShape(.capsule)
        .onTapGesture { isFocused = true }
        .glassEffect(.regular.interactive())
        .padding(.horizontal, 20)
        .padding(.bottom, 8)
    }
}
