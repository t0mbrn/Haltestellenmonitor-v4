import SwiftUI

struct SearchField: ViewModifier {
    @Binding var text: String
    let focusOnAppear: Bool
    @State private var isPresented: Bool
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
                .safeAreaBar(edge: .bottom) { field }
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
