//
//  KAIteApp.swift
//  KAIte
//
//  Created by 松下和也 on 2026/01/03.
//

import SwiftUI
import SQLiteData

@main
struct MyApp: App {
    init() {
        prepareDependencies {
            let databasePath = URL.documentsDirectory
                .appending(path: "kaite.sqlite")
                .path()
            let database: DatabaseQueue
            do {
                database = try DatabaseQueue(path: databasePath)
            } catch {
                print(error)
                fatalError()
            }

            var migrator = DatabaseMigrator()

            migrator.registerMigration("Create table") { db in
                try #sql("""
                    CREATE TABLE "chats" (
                        "id" TEXT PRIMARY KEY NOT NULL ON CONFLICT REPLACE DEFAULT (uuid()),
                        "title" TEXT NOT NULL,
                        "lastUpdated" TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP,
                        "createdAt" TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP
                    )
                """).execute(db)
                try #sql("""
                    CREATE TABLE "messages" (
                        "id" TEXT PRIMARY KEY NOT NULL ON CONFLICT REPLACE DEFAULT (uuid()),
                        "chatId" TEXT NOT NULL,
                        "role" TEXT NOT NULL,
                        "createdAt" TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP
                    )
                """).execute(db)
                try #sql("""
                    CREATE TABLE "blocks" (
                        "id" TEXT PRIMARY KEY NOT NULL ON CONFLICT REPLACE DEFAULT (uuid()),
                        "messageId" TEXT NOT NULL,
                        "kind" TEXT NOT NULL,
                        "content" TEXT NOT NULL,
                        "createdAt" TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP
                    )
                """).execute(db)
            }
            try! migrator.migrate(database)

            $0.defaultDatabase = database
        }
    }

    @State private var isLoading = true

    var body: some Scene {
        WindowGroup{
            RootView(viewModel: .init())
        }
    }
}
