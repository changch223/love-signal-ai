//
//  CourtWidget.swift
//  myakuariWidget
//
//  いちばん新しい事件の脈あり度。人に見られても困らないよう、相手の呼び名は出さない
//

import SwiftUI
import WidgetKit

struct CourtEntry: TimelineEntry {
    let date: Date
    let score: Int?
    let judgedAt: Date?
}

struct CourtProvider: TimelineProvider {
    func placeholder(in context: Context) -> CourtEntry {
        CourtEntry(date: .now, score: 62, judgedAt: .now)
    }

    func getSnapshot(in context: Context, completion: @escaping (CourtEntry) -> Void) {
        completion(context.isPreview ? placeholder(in: context) : current())
    }

    func getTimeline(in context: Context, completion: @escaping (Timeline<CourtEntry>) -> Void) {
        // 判決が出るたびにアプリ側から更新する
        completion(Timeline(entries: [current()], policy: .never))
    }

    private func current() -> CourtEntry {
        let shared = UserDefaults(suiteName: "group.CHIA.myakuari")
        return CourtEntry(date: .now, score: shared?.object(forKey: "latestScore") as? Int,
                          judgedAt: shared?.object(forKey: "latestDate") as? Date)
    }
}

private struct Pulse: Shape {
    func path(in r: CGRect) -> Path {
        var p = Path()
        let points: [(CGFloat, CGFloat)] = [(0, 0.5), (0.36, 0.5), (0.44, 0.08), (0.54, 0.96), (0.62, 0.3), (0.68, 0.5), (1, 0.5)]
        p.addLines(points.map { CGPoint(x: r.minX + r.width * $0.0, y: r.minY + r.height * $0.1) })
        return p
    }
}

struct CourtWidgetView: View {
    let entry: CourtEntry
    @Environment(\.widgetFamily) private var family

    private let ink = Color(red: 0.35, green: 0.19, blue: 0.22)
    private let pink = Color(red: 0.95, green: 0.39, blue: 0.55)

    var body: some View {
        Group {
            if family == .accessoryCircular {
                Gauge(value: Double(entry.score ?? 0), in: 0...100) { Image(systemName: "heart.fill") }
                currentValueLabel: { Text(entry.score.map(String.init) ?? "–") }
                .gaugeStyle(.accessoryCircular)
            } else {
                VStack(alignment: .leading, spacing: 4) {
                    Text("widget_name").font(.system(size: 13, weight: .bold, design: .rounded)).foregroundColor(ink)
                    Spacer(minLength: 0)
                    if let score = entry.score {
                        Text("\(score)%").font(.system(size: 42, weight: .heavy, design: .rounded)).foregroundColor(pink)
                            .minimumScaleFactor(0.7)
                        Pulse().stroke(pink, style: StrokeStyle(lineWidth: 2.5, lineCap: .round, lineJoin: .round))
                            .frame(height: 22)
                        if let date = entry.judgedAt {
                            Text(date, format: .dateTime.month().day()).font(.system(size: 12)).foregroundColor(ink.opacity(0.8))
                        }
                    } else {
                        Text("widget_empty").font(.system(size: 14, weight: .semibold)).foregroundColor(ink)
                        Spacer(minLength: 0)
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
            }
        }
        .privacySensitive()
        .containerBackground(for: .widget) {
            LinearGradient(colors: [Color(red: 1, green: 0.89, blue: 0.90), Color(red: 1, green: 0.96, blue: 0.93)],
                           startPoint: .top, endPoint: .bottom)
        }
    }
}

@main
struct CourtWidget: Widget {
    var body: some WidgetConfiguration {
        StaticConfiguration(kind: "CourtWidget", provider: CourtProvider()) { CourtWidgetView(entry: $0) }
            .configurationDisplayName("widget_name")
            .description("widget_desc")
            .supportedFamilies([.systemSmall, .accessoryCircular])
    }
}
