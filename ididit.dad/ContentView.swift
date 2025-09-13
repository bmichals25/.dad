//
//  ContentView.swift
//  ididit.dad
//
//  Created by Ben Michals on 9/12/25.
//

import SwiftUI

struct ContentView: View {
    var body: some View {
        NavigationStack {
            VStack(spacing: 24) {
                Spacer()

                Text(".dad")
                    .font(.system(size: 64, weight: .bold))
                    .multilineTextAlignment(.center)

                NavigationLink(destination: CameraView()) {
                    Text("Go")
                        .frame(minWidth: 160, minHeight: 44)
                }
                .buttonStyle(.borderedProminent)
                .controlSize(.large)

                Spacer()
            }
            .padding()
            .navigationTitle("")
            .navigationBarHidden(true)
        }
    }
}

#Preview {
    ContentView()
}
