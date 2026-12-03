import SwiftUI
import WorkoutCore

/// Placeholder screen until milestone M1 defines the workout model.
struct HomeView: View {
    var body: some View {
        NavigationStack {
            ContentUnavailableView {
                Label("No workouts yet", systemImage: "dumbbell")
            } description: {
                Text("WorkoutCore \(WorkoutCoreInfo.version)")
            }
            .navigationTitle("REA-Strong")
        }
    }
}

#Preview {
    HomeView()
}
