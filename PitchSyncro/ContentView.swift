//
//  ContentView.swift
//  PitchSyncro
//
//  Created by Work on 08/05/2024.
//

import SwiftUI


// SportsDataManager.swift
import Foundation

struct Event: Identifiable, Codable {
    let idEvent: String
    let strEvent: String
    let dateEvent: String?

    var id: String { idEvent }
}

class SportsDataManager: ObservableObject {
    @Published var leagueEvents = [Event]()
    @Published var roundEvents = [Event]()

    private let apiKey = "3"

    func fetchLeagueEvents(leagueId: String, season: String) {
        guard let url = URL(string: "https://www.thesportsdb.com/api/v1/json/\(apiKey)/eventsseason.php?id=\(leagueId)&s=\(season)") else { return }

        fetchAndDecode(url: url) { (response: EventsResponse) in
            self.leagueEvents = response.events ?? []
        }
    }

    func fetchRoundEvents(leagueId: String, round: String, season: String) {
        guard let url = URL(string: "https://www.thesportsdb.com/api/v1/json/\(apiKey)/eventsround.php?id=\(leagueId)&r=\(round)&s=\(season)") else { return }

        fetchAndDecode(url: url) { (response: EventsResponse) in
            self.roundEvents = response.events ?? []
        }
    }

    private func fetchAndDecode<T: Decodable>(url: URL, completion: @escaping (T) -> Void) {
        URLSession.shared.dataTask(with: url) { data, _, error in
            if let error = error {
                print("Error fetching data: \(error)")
                return
            }

            guard let data = data else { return }

            do {
                let decoder = JSONDecoder()
                let response = try decoder.decode(T.self, from: data)
                DispatchQueue.main.async {
                    completion(response)
                }
            } catch {
                print("Error decoding data: \(error)")
            }
        }.resume()
    }

    struct EventsResponse: Codable {
        let events: [Event]?
    }
}

// LeagueEventsView.swift
import SwiftUI

struct LeagueEventsView: View {
    @StateObject private var dataManager = SportsDataManager()
    @State private var leagueId = "4328"
    @State private var season = "2014-2015"

    var body: some View {
        NavigationView {
            VStack {
                TextField("Enter League ID", text: $leagueId)
                    .padding()
                    .textFieldStyle(RoundedBorderTextFieldStyle())

                TextField("Enter Season", text: $season)
                    .padding()
                    .textFieldStyle(RoundedBorderTextFieldStyle())

                Button("Fetch League Events") {
                    dataManager.fetchLeagueEvents(leagueId: leagueId, season: season)
                }
                .padding()
                .background(Color.blue)
                .foregroundColor(.white)
                .clipShape(Capsule())

                List(dataManager.leagueEvents) { event in
                    VStack(alignment: .leading) {
                        Text(event.strEvent)
                            .font(.headline)
                        Text("Date: \(event.dateEvent ?? "N/A")")
                    }
                }
            }
            .padding()
            .navigationTitle("League Events")
        }
    }
}

// RoundEventsView.swift
import SwiftUI

struct RoundEventsView: View {
    @StateObject private var dataManager = SportsDataManager()
    @State private var leagueId = "4328"
    @State private var round = "38"
    @State private var season = "2014-2015"

    var body: some View {
        NavigationView {
            VStack {
                TextField("Enter League ID", text: $leagueId)
                    .padding()
                    .textFieldStyle(RoundedBorderTextFieldStyle())

                TextField("Enter Round", text: $round)
                    .padding()
                    .textFieldStyle(RoundedBorderTextFieldStyle())

                TextField("Enter Season", text: $season)
                    .padding()
                    .textFieldStyle(RoundedBorderTextFieldStyle())

                Button("Fetch Round Events") {
                    dataManager.fetchRoundEvents(leagueId: leagueId, round: round, season: season)
                }
                .padding()
                .background(Color.blue)
                .foregroundColor(.white)
                .clipShape(Capsule())

                List(dataManager.roundEvents) { event in
                    VStack(alignment: .leading) {
                        Text(event.strEvent)
                            .font(.headline)
                        Text("Date: \(event.dateEvent ?? "N/A")")
                    }
                }
            }
            .padding()
            .navigationTitle("Round Events")
        }
    }
}

// ContentView.swift
import SwiftUI

struct ContentView: View {
    var body: some View {
        NavigationView {
            VStack {
                NavigationLink("View League Events", destination: LeagueEventsView())
                NavigationLink("View Round Events", destination: RoundEventsView())
            }
            .padding()
            .navigationTitle("Sports App")
        }
    }
}


#Preview {
    ContentView()
}
