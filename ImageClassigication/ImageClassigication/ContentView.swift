//
//  ContentView.swift
//  ImageClassigication
//
//  Created by Harish Kumar on 29/11/26.
//

import SwiftUI

struct ContentView: View {
    var body: some View {
        NavigationStack {
            List {
                NavigationLink("Fruits And Vegitables") {
                    ClassificationView()
                }
            }
            .navigationTitle("Classifications")
        }
    }
}

#Preview {
    ContentView()
}
