//
//  ContentView.swift
//  Verihubs SDK Integration Example
//
//  Created by Ditotisi Rasyid Sumpena on 26/10/25.
//

import SwiftUI

struct ContentView: View {
    
    var body: some View {
        VStack {
            Image(systemName: "globe")
                .imageScale(.large)
                .foregroundStyle(.tint)
            Text("Hello, world!")
            Text("Start Something")
            Button("Start Liveness") {
                print("Button clicked")
            }
            .buttonStyle(.borderedProminent)
        }
        .padding()
    }
}

#Preview {
    ContentView()
}
