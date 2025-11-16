//
//  UsageStatsView.swift
//  ChatApp
//
//  Usage statistics view
//

import SwiftUI
import Charts

struct UsageStatsView: View {
    @StateObject private var viewModel = UsageStatsViewModel()
    
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 20) {
                    if let usage = viewModel.usage {
                        // Daily Usage
                        UsageCard(
                            title: "Daily Usage",
                            used: usage.daily.used,
                            limit: usage.daily.limit,
                            percentage: usage.daily.percentage
                        )
                        
                        // Weekly Usage
                        UsageCard(
                            title: "Weekly Usage",
                            used: usage.weekly.used,
                            limit: usage.weekly.limit,
                            percentage: usage.weekly.percentage
                        )
                        
                        // Monthly Usage
                        UsageCard(
                            title: "Monthly Usage",
                            used: usage.monthly.used,
                            limit: usage.monthly.limit,
                            percentage: usage.monthly.percentage
                        )
                        
                        // Usage Chart
                        if !usage.daily.data.isEmpty {
                            VStack(alignment: .leading, spacing: 12) {
                                Text("Recent Usage")
                                    .font(.headline)
                                    .padding(.horizontal)
                                
                                Chart(usage.daily.data, id: \.created_at) { record in
                                    BarMark(
                                        x: .value("Time", record.created_at, unit: .hour),
                                        y: .value("Tokens", record.tokens_used)
                                    )
                                    .foregroundStyle(Color.blue.gradient)
                                }
                                .frame(height: 200)
                                .padding(.horizontal)
                            }
                            .background(Color(.systemGray6))
                            .cornerRadius(12)
                            .padding(.horizontal)
                        }
                        
                        // Model Usage
                        VStack(alignment: .leading, spacing: 12) {
                            Text("Model Usage")
                                .font(.headline)
                                .padding(.horizontal)
                            
                            ForEach(modelUsageData(from: usage.daily.data), id: \.model) { item in
                                HStack {
                                    Text(item.model)
                                        .font(.subheadline)
                                    Spacer()
                                    Text("\(item.count) requests")
                                        .font(.caption)
                                        .foregroundColor(.secondary)
                                }
                                .padding(.horizontal)
                                
                                if item.model != modelUsageData(from: usage.daily.data).last?.model {
                                    Divider()
                                }
                            }
                        }
                        .background(Color(.systemGray6))
                        .cornerRadius(12)
                        .padding(.horizontal)
                        
                    } else if viewModel.isLoading {
                        VStack(spacing: 16) {
                            ProgressView()
                            Text("Loading usage stats...")
                                .font(.headline)
                                .foregroundColor(.secondary)
                        }
                        .frame(maxWidth: .infinity, minHeight: 400)
                    } else if let error = viewModel.error {
                        VStack(spacing: 16) {
                            Image(systemName: "exclamationmark.triangle")
                                .font(.system(size: 60))
                                .foregroundColor(.orange)
                            
                            Text("Error loading stats")
                                .font(.headline)
                                .foregroundColor(.secondary)
                            
                            Text(error)
                                .font(.caption)
                                .foregroundColor(.secondary)
                                .multilineTextAlignment(.center)
                            
                            Button("Retry") {
                                viewModel.loadUsageStats()
                            }
                            .buttonStyle(.borderedProminent)
                        }
                        .frame(maxWidth: .infinity, minHeight: 400)
                    }
                }
                .padding(.vertical)
            }
            .navigationTitle("Usage Statistics")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Close") {
                        // Dismiss sheet
                    }
                }
            }
        }
    }
    
    private func modelUsageData(from records: [UsageStats.UsageRecord]) -> [(model: String, count: Int)] {
        let grouped = Dictionary(grouping: records) { $0.model }
        return grouped.map { (model: $0.key, count: $0.value.count) }
            .sorted { $0.count > $1.count }
    }
}

struct UsageCard: View {
    let title: String
    let used: Int
    let limit: Int
    let percentage: Int
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text(title)
                    .font(.headline)
                Spacer()
                Text("\(percentage)%")
                    .font(.subheadline)
                    .foregroundColor(percentage > 80 ? .red : .secondary)
            }
            
            ProgressView(value: Double(used), total: Double(limit)) {
                Text("\(used) / \(limit) tokens")
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
            .progressViewStyle(.linear)
            
            if percentage > 80 {
                Label("Approaching limit", systemImage: "exclamationmark.triangle")
                    .font(.caption)
                    .foregroundColor(.orange)
            }
        }
        .padding()
        .background(Color(.systemGray6))
        .cornerRadius(12)
        .padding(.horizontal)
    }
}

class UsageStatsViewModel: ObservableObject {
    @Published var usage: UsageStats?
    @Published var isLoading = false
    @Published var error: String?
    
    private let supabaseService = SupabaseService.shared
    
    init() {
        loadUsageStats()
    }
    
    func loadUsageStats() {
        isLoading = true
        
        Task {
            do {
                let stats = try await supabaseService.getUsageStats()
                await MainActor.run {
                    self.usage = stats
                    self.isLoading = false
                }
            } catch {
                await MainActor.run {
                    self.error = error.localizedDescription
                    self.isLoading = false
                }
            }
        }
    }
}