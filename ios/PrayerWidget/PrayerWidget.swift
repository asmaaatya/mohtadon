import WidgetKit
import SwiftUI

struct Provider: TimelineProvider {
    func placeholder(in context: Context) -> PrayerEntry {
        PrayerEntry(date: Date(), name: "الفجر", time: "04:30 ص", targetDate: Date().addingTimeInterval(3600), progress: 0.5)
    }

    func getSnapshot(in context: Context, completion: @escaping (PrayerEntry) -> ()) {
        let entry = PrayerEntry(date: Date(), name: "الفجر", time: "04:30 ص", targetDate: Date().addingTimeInterval(3600), progress: 0.5)
        completion(entry)
    }

    func getTimeline(in context: Context, completion: @escaping (Timeline<Entry>) -> ()) {
        let sharedDefaults = UserDefaults(suiteName: "group.com.example.mohtadon")
        
        let name = sharedDefaults?.string(forKey: "next_prayer_name") ?? "غير محدد"
        let time = sharedDefaults?.string(forKey: "next_prayer_time") ?? "--:--"
        let targetString = sharedDefaults?.string(forKey: "next_prayer_target_time") ?? "0"
        let targetMillis = Double(targetString) ?? 0.0
        let progressString = sharedDefaults?.string(forKey: "next_prayer_progress") ?? "0.0"
        let progress = Double(progressString) ?? 0.0

        let targetDate = targetMillis > 0 ? Date(timeIntervalSince1970: targetMillis / 1000.0) : Date()

        let entry = PrayerEntry(
            date: Date(),
            name: name,
            time: time,
            targetDate: targetDate,
            progress: progress
        )

        let timeline = Timeline(entries: [entry], policy: .atEnd)
        completion(timeline)
    }
}

struct PrayerEntry: TimelineEntry {
    let date: Date
    let name: String
    let time: String
    let targetDate: Date
    let progress: Double
}

struct PrayerWidgetEntryView : View {
    var entry: Provider.Entry

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack(alignment: .center) {
                // Name on the Right (RTL: First element)
                VStack(alignment: .leading, spacing: 2) {
                    Text("الصلاة القادمة")
                        .font(.system(size: 14, weight: .medium))
                        .foregroundColor(Color.white.opacity(0.9))
                    Text(entry.name)
                        .font(.system(size: 28, weight: .bold))
                        .foregroundColor(.white)
                }
                
                Spacer()
                
                // Time on the Left
                HStack(spacing: 6) {
                    Image(systemName: "clock")
                        .font(.system(size: 14, weight: .bold))
                        .foregroundColor(.white)
                    Text(entry.time)
                        .font(.system(size: 16, weight: .bold))
                        .foregroundColor(.white)
                }
                .padding(.horizontal, 12)
                .padding(.vertical, 8)
                .background(
                    RoundedRectangle(cornerRadius: 16)
                        .fill(Color.white.opacity(0.2))
                        .overlay(
                            RoundedRectangle(cornerRadius: 16)
                                .stroke(Color.white.opacity(0.3), lineWidth: 1)
                        )
                )
            }
            
            Spacer()
            
            HStack(alignment: .bottom) {
                Text("متبقي على الأذان")
                    .font(.system(size: 14))
                    .foregroundColor(Color.white.opacity(0.9))
                
                Spacer()
                
                Text(entry.targetDate, style: .timer)
                    .font(.system(size: 20, weight: .bold))
                    .foregroundColor(.white)
                    .multilineTextAlignment(.trailing)
            }
            
            ProgressView(value: entry.progress, total: 1.0)
                .progressViewStyle(LinearProgressViewStyle(tint: .white))
                .background(Color.white.opacity(0.2))
                .cornerRadius(4)
                .padding(.top, 4)
        }
        .environment(\.layoutDirection, .rightToLeft)
    }
}

struct PrayerWidget: Widget {
    let kind: String = "PrayerWidget"

    var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: Provider()) { entry in
            if #available(iOS 17.0, *) {
                PrayerWidgetEntryView(entry: entry)
                    .containerBackground(
                        LinearGradient(
                            gradient: Gradient(colors: [
                                Color(red: 23/255, green: 138/255, blue: 159/255).opacity(0.8),
                                Color(red: 23/255, green: 138/255, blue: 159/255).opacity(0.95)
                            ]),
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        ),
                        for: .widget
                    )
            } else {
                PrayerWidgetEntryView(entry: entry)
                    .padding()
                    .background(
                        LinearGradient(
                            gradient: Gradient(colors: [
                                Color(red: 23/255, green: 138/255, blue: 159/255).opacity(0.8),
                                Color(red: 23/255, green: 138/255, blue: 159/255).opacity(0.95)
                            ]),
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
            }
        }
        .configurationDisplayName("وقت الصلاة")
        .description("عرض وقت الصلاة القادمة والمتبقي لها.")
        .supportedFamilies([.systemMedium])
    }
}
