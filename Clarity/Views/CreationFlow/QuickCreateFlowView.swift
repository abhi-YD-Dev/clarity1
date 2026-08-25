import SwiftUI

struct QuickCreateFlowView: View {
    var body: some View {
        NavigationStack {
            CreateConceptView(isQuickCreate: true)
        }
    }
}
