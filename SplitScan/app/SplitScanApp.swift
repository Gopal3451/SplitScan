//
//  SplitScanApp.swift
//  SplitScan
//
//  Created by Gopal Kumar on 26/11/26.
//

import SwiftUI
import SwiftData

@main
struct SplitScanApp: App {

    var body: some Scene {
        WindowGroup {
            ContentView()
        }
        .modelContainer(for: Receipt.self)
        
    }
}
